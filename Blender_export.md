Blender export
--------------

Once Splash is compiled, a Blender addon is packaged, ready for installation. This addon allows to:
- create a draft scene (textured objects + cameras) and export them as a Splash configuration file,
- send in real-time, through shmdata, meshes and textures from Blender to Splash.

To install it, open the Blender User Preferences window, select the "Add-ons" panel, then "Install from File...". Navigate to the ./addons/blender subdirectory of the Splash sources and choose "blenderSplash.zip". Now activate the addon which should appear in the "User" categorie. The addon is also available separately from the [Splash releases page](https://github.com/sat-metalab/splash/releases), along some Blender examples. It needs a recent version of Blender in order to work (2.72 or newer).

This tool also needs the Python Shmdata module to be installed. By default, if compiled from sources, it will be installed in /usr/local/lib/python3/dist-packages, so you have to make sure that this directory is add in your PYTHONPATH environment variable. To add it, copy this line in your ~/.bash_profile file:

```
PYTHONPATH='${PYTHONPATH}:/usr/local/lib/python3/dist-packages'
```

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
- Mesh
- Image, which also gives access to Syphon textures
- Gui, which is a special Window dedicated to displaying the user interface. It has to be the first node linked to the first Scene of the configuration.

Any configuration has to have one World node, at least one Scene, one Window and one Camera. It also needs one Object, Image and Mesh to have something to project. The simplest (useful) configuration then looks like this:

![Simplest configuration](./images/blender_node_example.png)

Once the configuration is complete, the exportation is done through the "Export configuration" button of the World node. Note that there can be multiple Word nodes, allowing for multiple configurations to be held in a single tree. If a Blender mesh has been selected through a Mesh node, it will be exported as an OBJ file. And if a Blender camera has been selected through a Camera node, its parameters (intrinsics and extrinsics) will be used during the export.

You can also export only a part of the configuration, more precisely only data related to images and 3D models, through the "Export project" button of the World node. This allows for changing the projection surface and the projected media, while keeping the calibration. In practice, the user has to load a configuration file, then a project file from the Splash GUI.

Laatly, it is also possible to export only the 3D models through the "Export 3D models" button. This is useful as Splash uses specific OBJ export parameters, and it exports all 3D models at once.
