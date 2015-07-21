Blender export
--------------

Once Splash is compiled, a Blender addon is packaged, ready for installation. This addon allows to:
- create a draft scene (textured objects + cameras) and export them as a Splash configuration file,
- send in real-time, through shmdata, meshes and textures from Blender to Splash.

To install it, open the Blender User Preferences window, select the "Add-ons" panel, then "Install from File...". Navigate to the ./addons/blender subdirectory of the Splash sources and choose "blenderSplash.zip". Now activate the addon which should appear in the "User" categorie.

The addon adds a panel in the Tool shelf called "Video Mapping", where you can activate the real-time sending of meshes (and choose its frequency). It is also possible to send textures through this panel, also they are not sent in real-time but once for each click.

![Blender realtime videomapping toolbox](./images/blender_video_mapping.jpeg)

It also adds a subpanel in the Object section of the Properties view, named "Splash parameters". This subpanel is visible for meshes and cameras, and allows for chosing export parameters. The scene can then be exported through File > Export > Export to Splash.

![Blender mesh export](./images/blender_export_object.jpeg)
![Blender camera export](./images/blender_export_camera.jpeg)
