This is a perfect candidate for a **QML + JavaScript** implementation. Since your existing `snow.html` likely uses a `<canvas>` or basic JS physics loop, we can map that logic directly into a QML `Canvas` or a `Timer` driven animation.

Here is a PRD-style prompt you can hand to an LLM (like Claude) to generate the boilerplate and logic.

---

# PRD Spec: "Snowfall" KDE Plasma Wallpaper Plugin

## 1. Objective

Translate a Canvas-based JavaScript "Snowfall" animation into a native KDE Plasma Wallpaper Plugin (Plasma 6/Qt 6) using QML and JavaScript.

## 2. Technical Stack

* **Framework:** KDE Plasma 6 (Qt 6 / QML)
* **Language:** QML for UI/Structure, JavaScript for physics logic.
* **Distribution Format:** Standard Plasma Wallpaper Package structure.

## 3. Package Structure

The AI should generate the following file tree:

```text
com.github.nealhardesty.snow/
├── metadata.json           # Plugin definition
└── contents/
    ├── ui/
    │   ├── main.qml        # Main wallpaper entry point
    │   └── config.qml      # Configuration UI
    └── config/
        └── main.xml        # Configuration schema (KConfig)

```

## 4. Functional Requirements

### A. The Animation Engine

* **Logic:** Port the physics from the provided `snow.html` (flake generation, gravity, wind/drift, and screen-wrapping).
* **Rendering:** Use a QML `Canvas` element or a `Repeater` with `Image` elements for the snowflakes.
* **Performance:** The animation must pause when the wallpaper is not visible (handled by the `Wallpaper.visibility` property).

### B. Configuration Options (KConfig)

Users should be able to adjust the following in the Desktop Settings:

1. **Flake Count:** Slider (10 to 500).
2. **Snow Color:** Color Picker (Default: White).
3. **Wind Speed:** Slider/Spinbox.
4. **Background Image/Color:** Allow the user to pick a base color or image to snow "over."

## 5. Implementation Prompt for AI

**Copy and paste this into Claude/GPT:**

> "I need to create a KDE Plasma 6 Wallpaper Plugin. Please generate the code for a 'Snowfall' wallpaper based on these requirements:
> 1. **metadata.json**: Set the ID to `com.github.nealhardesty.snow`, name to 'Snowfall', and category to 'MovingImage'. Ensure it uses the `Plasma/Wallpaper` KPackage structure for Qt 6.
> 2. **contents/ui/main.qml**: Use a `Rectangle` as the root. Inside, implement a `Canvas` that draws white circles (snowflakes).
> * Port this logic: Snowflakes should have varying sizes, fall at different speeds, and drift horizontally.
> * Use `onPaint` for rendering and a `Timer` (running at 60fps) to update snowflake positions.
> * Ensure the animation respects the `wallpaper.configuration` values for flake count and speed.
> 
> 
> 3. **contents/config/main.xml**: Define configuration entries for `FlakeCount` (int), `SnowColor` (color), and `FallSpeed` (double).
> 4. **contents/ui/config.qml**: Create a simple settings UI using `Kirigami` or `QtQuick.Controls` that allows the user to modify these values.
> 
> 
> Base the animation logic on a standard HTML5 Canvas snow effect: flakes reset to the top once they hit the bottom height."

---

## 6. How to Test Your "Toy" Wallpaper

Once the AI gives you the code, here is how you "install" it to test:

1. **Create the Folder:** `mkdir -p ~/.local/share/plasma/wallpapers/com.github.nealhardesty.snow`
2. **Move the Files:** Place the files the AI generated into that folder following the structure in Section 3.
3. **Refresh Plasma:**
Run `plasmashell --replace &` (or simply log out and back in).
4. **Select it:** Right-click desktop -> **Configure Desktop and Wallpaper** -> Select **Snowfall** from the Wallpaper Type dropdown.

### Developer Pro-Tip:

Since you are a Data Engineer, you might find QML's **`Timer`** vs **`Animator`** types interesting. For a "toy" project, a `Timer` is fine, but for the smoothest performance (60fps without jitters), ask the AI to use `FrameAnimation` (introduced in Qt 6) which syncs perfectly with the screen's refresh rate.


# Extra Notes
This app should be as optimized as possible.  Battery drain should be kept to a minimum, while preserving the functionality.
