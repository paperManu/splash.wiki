User interface
--------------

__[Graphical user interface](#gui)__

__[Calibration](#calibration)__

__[Blender export](#blender_export)__

<a name="gui"></a>
## Graphical user interface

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

<a name="calibration"></a>
## Calibration

### Geometrical calibration

This is a (very) preliminary guide to projector calibration in Splash, feel free to report any error or useful addition.

The way calibration works in Splash is to reproduce as closely as possible the parameters of the physical projectors onto a virtual camera. This includes its intrinsic parameters (field of view, shifts) as well as its extrinsic parameters (position and orientation). Roughly, to find these parameters we will set a few point - pixel pairs (at least six of them) and then ask Splash to find values which minimizes the squared sum of the differences between point projections and the associated pixel position.

Once the configuration file is set and each videoprojector has an output, do the following on the screen which has the GUI:

- Press Ctrl + 'Tab' to make the GUI appear,
- open the camera views, in the Views panel of the GUI,
- select the camera to calibrate by clicking in the camera list on the left,
- press Ctrl + 'W' to switch the view to wireframe,
- left click on a vertex to select it,
- Shift + left click to specify the position where this vertex should be projected. You can move this projection with the arrow keys,
- to delete an erroneous point, Ctrl + left click on it,
- continue until you have seven pairs of point - projection. You can orientate the view with the mouse (right click + drag) and zoom in / out with the wheel,
- press 'C' to ask for calibration.

![Geometrical calibration](./images/geometrical_calibration_overview.jpg)

At this point, you should have a first calibration. Pressing 'C' multiple times can help getting a better one, as is adding more pairs of points - projection. You can go back to previous calibration by pressing Ctrl + 'Z' (still while hovering the camera view).

Once you are happy with the result, you can go back to textured rendering by pressing Ctrl + 'T' and save the configuration by pressing Ctrl + 'S'. It is advised to save after each calibrated camera (you never know...). Also, be aware that the calibration points are saved, so you will be able to update them after reloading the project. They are not dependent of the 3D model, so you can for example calibrate with a simple model, then change it for a high resolution model of the projection surface.

### Projection warping

For these cases where you 3D model does not exactly match the projection surface (lack of proper physical measures, inflatable dome, plans do not match the real surface...), you can use projection warping to correct these last few spots where the projectors do not match. It is meant to be used as a last resort tool, as it will by definition produce a deformed output.

Projection warping allows for projection deformation according to a set of control points, from which a Bezier patch is computed. The result is a continuous deformation which can help making two projections match.

The user interface to control warping is similar to the camera calibration interface:

- Press Ctrl + 'Tab' to open the GUI,
- open the Warp panel,
- select the projection you want to warp by clicking in the projection list on the left,
- a grid appears on the desired projection: while still in the GUI, you can move the control points (the vertices of the grid),
- when satisfied, close the Warp panel to make the grid disappear.

![Projection warping](./images/projection_warping.jpg)

### Color calibration

__Note__: color calibration is still experimental

Color calibration is done by capturing (automatically) a bunch of photographs of the projected surface, so as to compute a common color and luminance space for all the videoprojectors. Note that Splash must have been compiled with GPhoto support for color calibration to be available. Also, color calibration does not need any geometric calibration to be done yet, although it would not make much sense to have color calibration without geometric calibration.

- Connect a PTP-compatible camera to the computer. The list of compatible cameras can be found [there](http://gphoto.org/proj/libgphoto2/support.php).
- Set the camera in manual mode, chose sensitivity (the lower the better regarding noise) and the aperture (between 1/5.6 and 1/8 to reduce vignetting).
- Open the GUI by pressing Ctrl + 'Tab'.
- Go to the Control panel, find the "colorCalibrator" object in the list.
- Set the various options, default values are a good start:
    - colorSamples is the number of samples taken for each channel of each projector,
    - detectionThresholdFactor has an effect on the detection of the position of each projector,
    - equalizeMethod gives the choice between various color balance equalization methods:
        - 0: select a mean color balance of all projectors base balance,
        - 1: select the color balance of the weakest projector,
        - 2: select the color balance which would give the highest global luminance,
    - imagePerHDR sets the number of shots to create the HDR images on which color values will be measured,
    - hdrStep sets the stops between two shots to create an HDR image.
- Press Ctrl + 'O' or click on "Calibrate camera response" in the Base commands panel, to calibrate the camera color response,
- Press Ctrl + 'P' or click on "Calibrate displays / projectors" to launch the projector calibration.

Once done, calibration is automatically activated. It can be turned off by pressing Ctrl + 'L' or by clicking on "Activate correction". If the process went well, the luminance and color balance of the projectors should match more closely. If not, there are a few things to play with:

- Projector detection could have gone wrong. Check in the logs (in the console) that the detected positions make sense. If not, increase or decrease the detectionThresholdFactor and retry.
- The dynamic range of the projectors could be too wide. If so you would notice in the logs that there seem to be a maximum clamping value in the HDR measurements. If so, increase the imagePerHDR value.

While playing with the values, do not hesitate to lower the colorSamples to reduce the calibration time. Once everything seems to run, increase it again to do the final calibration.

Also, do not forget to save the calibration once you are happy with the results!

### Blending

The blending algorithm uses vertex attributes to store the blending attributes. An OpenGL context version of at least 4.3 activates the vertex blending, otherwise no blending is available.

To activate the blending, and as long as calibration is done correctly, one only has to press Ctrl + 'B'. If vertex blending is available, pressing Ctrl + Alt + 'B' will recalculate the blending at each frame (meaning that it can handle moving objects!).

Blending through a blending map is known to have some issues in specific cases which were not solved yet, but seem to be mostly related to the mesh. In particular, try replacing the mesh with a more / less refined one to check if it solves the issue. Note that the blending map is not saved but computed each time a file is loaded (if set so in the configuration file).

Vertex blending also has some issues, most of which can be handled by tweaking the blending parameters of the cameras: blendWidth and blendPrecision. To find the best values, activate blending with Ctrl + Alt + 'B', tune the parameters, and check the result.


<a name="blender_export"></a>
## Blender export

Once Splash is compiled, a Blender addon is packaged, ready for installation. This addon allows to:
- create a draft scene (textured objects + cameras) and export them as a Splash configuration file,
- send in real-time, through shmdata, meshes and textures from Blender to Splash.

To install it, open the Blender User Preferences window, select the "Add-ons" panel, then "Install from File...". Navigate to the ./build/addons/blender subdirectory of the Splash sources and choose "blenderSplash.zip". Now activate the addon which should appear in the "User" categorie. The addon is also available separately from the [Splash releases page](https://github.com/paperManu/splash/releases), along some Blender examples. It needs a recent version of Blender in order to work (2.72 or newer).

This tool also needs the Python Shmdata module to be installed. By default, if compiled from sources, it will be installed in /usr/local/lib/python3/dist-packages, so you have to make sure that this directory is add in your PYTHONPATH environment variable. To add it, copy this line in your ~/.bash_profile file:

```
PYTHONPATH='${PYTHONPATH}:/usr/local/lib/python3/dist-packages'
```

Note also that you need to have the Numpy Python module to be installed.

The addon adds a panel in the Tool shelf called "Splash", where you can activate the real-time sending of meshes (and choose its frequency). It is also possible to send textures through this panel, also they are not sent in real-time but once for each click.

![Blender realtime videomapping toolbox](./images/blender_video_mapping.jpeg)

More importantly, it adds a new type of trees accessible through the "Node Editor" view. There, one can create from scratch a new configuration by linking nodes which hold the same parameters as their Splash counterparts. To add a new tree, select the "Splash tree" tree type in the menu bar, and click on "New".

![Blender node view](./images/blender_node_view.png)

To add a node, press Shift + A or use the tool shelf. Only the most useful objects are available in this addon. Basically, it is meant to give access to any kind of configuration, but not to some alternative uses of Splash. The following nodes are available (see the Software architecture pages for reference):
- World
- Scene
- Window
- Camera
- Object
- Probe
- Mesh
- Image, which also gives access to Syphon textures
- Gui, which is a special Window dedicated to displaying the user interface. It has to be the first node linked to the first Scene of the configuration.

Any configuration has to have one World node, at least one Scene, one Window and one Camera. It also needs one Object, Image and Mesh to have something to project. The simplest (useful) configuration then looks like this:

![Simplest configuration](./images/blender_node_example.png)

Once the configuration is complete, the exportation is done through the "Export configuration" button of the World node. Note that there can be multiple Word nodes, allowing for multiple configurations to be held in a single tree. If a Blender mesh has been selected through a Mesh node, it will be exported as an OBJ file. And if a Blender camera has been selected through a Camera node, its parameters (intrinsics and extrinsics) will be used during the export.

You can also export only a part of the configuration, more precisely only data related to images and 3D models, through the "Export project" button of the World node. This allows for changing the projection surface and the projected media, while keeping the calibration. In practice, the user has to load a configuration file, then a project file from the Splash GUI.

Laatly, it is also possible to export only the 3D models through the "Export 3D models" button. This is useful as Splash uses specific OBJ export parameters, and it exports all 3D models at once.
