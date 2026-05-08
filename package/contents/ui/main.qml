/*
 * Snowfall — KDE Plasma 6 wallpaper plugin
 *
 * Battery-conscious design:
 *   - FrameAnimation (vsync-aligned, never over-renders).
 *   - FrameAnimation pauses outright when the window is hidden/minimised,
 *     so a covered desktop costs zero CPU/GPU.
 *   - Optional FPS cap accumulates frame budget for users who want to
 *     drop below the screen refresh rate (e.g. 30 fps on a laptop).
 *   - Single Canvas FBO draw call per frame; flake pool is pre-allocated.
 */
import QtQuick
import QtQuick.Window

Rectangle {
    id: root
    color: wallpaper.configuration.BackgroundMode === 1
           ? "black"
           : wallpaper.configuration.BackgroundColor

    // --- Background image (optional) ---------------------------------------
    Image {
        id: bgImage
        anchors.fill: parent
        source: wallpaper.configuration.BackgroundMode === 1
                ? wallpaper.configuration.BackgroundImage
                : ""
        visible: status === Image.Ready
        fillMode: Image.PreserveAspectCrop
        cache: true
        asynchronous: true
        smooth: true
        mipmap: true
    }

    // --- Snow canvas -------------------------------------------------------
    Canvas {
        id: canvas
        anchors.fill: parent

        // GPU-backed: render is composited as a texture, not re-uploaded.
        renderTarget: Canvas.FramebufferObject
        renderStrategy: Canvas.Cooperative
        antialiasing: true

        // Pool of flake objects. Reused across the lifetime of the wallpaper.
        property var flakes: []
        // Time bucket for FPS-capping (ms remaining until next physics step).
        property real frameBudget: 0

        function rng(min, max) { return min + Math.random() * (max - min); }

        function makeFlake(spawnAtTop) {
            var r = rng(0.8, 3.2);
            return {
                x: Math.random() * width,
                // If spawnAtTop, drop in from above the viewport; otherwise
                // distribute across the full height so we don't see a wave
                // of flakes appearing all at once on first run.
                y: spawnAtTop ? -r - Math.random() * height * 0.5
                              : Math.random() * height,
                r: r,
                // Bigger flakes fall faster (parallax).
                vy: r * 0.55 + Math.random() * 0.4,
                // Per-flake horizontal drift amplitude and phase.
                driftAmp: rng(0.15, 0.6),
                driftRate: rng(0.0008, 0.002),
                phase: Math.random() * Math.PI * 2,
                alpha: rng(0.55, 1.0)
            };
        }

        function rebuildPool() {
            var target = wallpaper.configuration.FlakeCount;
            // Resize in place to avoid thrashing the JS engine if the user
            // is dragging the slider.
            if (flakes.length < target) {
                for (var i = flakes.length; i < target; i++) {
                    flakes.push(makeFlake(false));
                }
            } else if (flakes.length > target) {
                flakes.length = target;
            }
        }

        function step(dtMs) {
            var w = width, h = height;
            if (w <= 0 || h <= 0) return;

            var fall = wallpaper.configuration.FallSpeed;
            var wind = wallpaper.configuration.WindSpeed;
            // Pixel scale is normalised to 60fps so values "feel" the same
            // regardless of refresh rate or fps cap.
            var k = dtMs * 0.06;

            for (var i = 0, n = flakes.length; i < n; i++) {
                var f = flakes[i];
                f.phase += f.driftRate * dtMs;
                f.y += f.vy * fall * k;
                f.x += (wind + Math.sin(f.phase) * f.driftAmp) * k;

                // Vertical wrap: respawn at top once below the viewport.
                if (f.y - f.r > h) {
                    f.y = -f.r;
                    f.x = Math.random() * w;
                }
                // Horizontal wrap: keep wind-blown flakes on screen.
                if (f.x < -f.r)       f.x += w + f.r * 2;
                else if (f.x > w + f.r) f.x -= w + f.r * 2;
            }
        }

        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);

            var color = wallpaper.configuration.SnowColor;
            ctx.fillStyle = color;

            // Group draws by alpha bucket would help if alphas were few,
            // but with continuous alpha the overhead of bucketing exceeds
            // its win. Pay the globalAlpha set per flake.
            for (var i = 0, n = flakes.length; i < n; i++) {
                var f = flakes[i];
                ctx.globalAlpha = f.alpha;
                ctx.beginPath();
                ctx.arc(f.x, f.y, f.r, 0, Math.PI * 2);
                ctx.fill();
            }
            ctx.globalAlpha = 1.0;
        }

        Component.onCompleted: rebuildPool()

        // Re-distribute when the wallpaper is first laid out so flakes
        // aren't bunched at x=0.
        onWidthChanged: if (width > 0) repositionFlakes()
        onHeightChanged: if (height > 0) repositionFlakes()

        function repositionFlakes() {
            for (var i = 0; i < flakes.length; i++) {
                if (flakes[i].x === 0 && flakes[i].y === 0) {
                    flakes[i] = makeFlake(false);
                }
            }
        }
    }

    // --- Reactive config wiring -------------------------------------------
    Connections {
        target: wallpaper.configuration
        function onFlakeCountChanged() { canvas.rebuildPool(); }
    }

    // --- Animation driver --------------------------------------------------
    //
    // FrameAnimation is the Qt 6 vsync-aligned animator. It only fires while
    // `running` is true, and we gate `running` on window visibility so a
    // covered/minimised desktop incurs no work.
    FrameAnimation {
        id: ticker
        running: root.visible
                 && Window.window !== null
                 && Window.window.visibility !== Window.Hidden
                 && Window.window.visibility !== Window.Minimized

        onTriggered: {
            // dt in ms. frameTime is seconds in Qt 6.
            var dt = frameTime * 1000.0;
            // Guard against pathological dt values (e.g. tab restored from
            // suspend) that would catapult flakes off screen.
            if (dt > 100) dt = 100;

            // Optional fps cap: only step when enough budget has accumulated.
            var cap = wallpaper.configuration.MaxFps;
            if (cap > 0 && cap < 120) {
                canvas.frameBudget += dt;
                var slice = 1000.0 / cap;
                if (canvas.frameBudget < slice) return;
                dt = canvas.frameBudget;
                canvas.frameBudget = 0;
            }

            canvas.step(dt);
            canvas.requestPaint();
        }
    }
}
