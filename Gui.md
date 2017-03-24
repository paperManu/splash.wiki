User interface
--------------

The user interface is currently separated in two parts: the first one is the json configuration file, where the Cameras, Windows and various Images and Meshes are set. There is currently no way to add any of these objects during runtime, although it is planned.

The second part is a GUI which appears in the very first Window created (this means that if you prefer having the GUI in its own window, you can specify the first window as empty, i.e. no link to anything, this can be very handy). Once Splash is launched, the GUI appears by pressing Ctrl + Tab. The Splash Control Panel is divided in subpanels, as follows:

![Splash control panel](./images/gui.png)

- Base commands: contains very generic commands, like saving and computing the blending map,
- Shortcuts: a list of the shortcuts,
- Timings: shows a few timings regarding the performance of Splash, like the framerate,
- Controls: gives control over global parameters,
- Media: allows for changing input files,
- Filters: shows all image filters, useful when multiple filters are used in cascade on a single input media,
- Meshes: allows for changing 3D models,
- Cameras: shows a global view of the projection surface, which can be switched to any of the configured Cameras. This panel is also used to set geometric calibration up,
- Warp: this is where projection warping is modified, in these cases where the projection surface is not perfectly reproduced by the 3D model.
