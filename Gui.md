User interface
--------------

The user interface is currently separated in two parts: the first one is the json configuration file, where the Cameras, Windows and various Images and Meshes are set. There is currently no way to add any of these objects during runtime, although it is planned.

The second part is a GUI which appears in the very first Window created (this means that if you prefer having the GUI in its own window, you can specify the first window as empty, i.e. no link to anything, this can be very handy). Once Splash is launched, the GUI appears by pressing Ctrl + Tab. The Splash Control Panel is divided in subpanels, as follows:

![Splash control panel](./images/gui.jpeg)

- Base commands: contains very generic commands, like saving and computing the blending map,
- Templates: a set of pre-defined configurations, which the user can use as a start,
- Shortcuts: shows a list of the shortcuts,
- Timings: shows a few timings regarding the performance of Splash, like the framerate,
- Logs: shows the last log messages, replicated from the ones sent to the console,
- Controls: shows a node-view of the configuration, and gives control over the parameters of the various objects,
- Views: shows a global view of the projection surface, which can be switched to any of the configured Cameras. This panel is also used to set geometric calibration up,
- Performance Graph: a more detailed view of the performance of Splash, displaying all the timers implemented in the loop to detect bottlenecks.
