Walkthrough
-----------

This section shows two different ways of using Splash through two examples. The first one concentrate on how Splash was meant to be used, which is also the only approach where blending multiple projectors works. The second one shows an alternative usage involving the Blender addon to map an object in a more user-friendly manner, closer to what exists in softwares like MadMapper.

Both these examples rely on the Blender exporter, so you will need to install [Blender](https://blender.org) as well as the [Splash addon](./Blender_export).

[Multi-projector-friendly example](#multi_projector_friendly)

[Shape placement example](#shape_placement)

<a name="multi_projector_friendly"></a>
Multi-projector-friendly example
--------------------------------
This example will show how to project onto a known object for which we have a 3D model. And despite the title we will not calibrate multiple projectors, but adding one (or more) will be quite straight-forward once you get the idea of how geometrical calibration works. The workflow is as follows:
- create a 3D model of the object which will serve as a projection surface,
- export from Blender a draft configuration file,
- open the file in Splash, calibrate the projector,
- add some content playing onto the object.

### Create a 3D model of the object, as well as the draft scene
To keep things simple, the projection surface will be a simple box, or a cube in our case. This makes the creation of the 3D model easy, which is good as it is a bit out of the scope of Splash. Indeed, Splash is dedicated to handling the videoprojectors, not creating the 3D model. So creating the model from the dimensions of the real object is an option, [photogrammetry](https://en.wikipedia.org/wiki/Photogrammetry) is another.

So, assuming you know how to use Blender, at this point we have a real object and its virtual counterpart, which looks quite similar geometry-wise. I took the chance not to measure the plaster cube, which proved sufficient if not perfect in the following steps.

![Real object](./images/realObject.jpg) ![Virtual object](./images/virtualObject.jpg)

A useful note is that projector calibration needs the user to set at least seven points for each projectors, which means that each projector must see at least seven vertices. So add some vertices (i.e. using subdivision) if your model is a simple cube.

We need some texture coordinates for the projection mapping to happen, you can add them simply by entering Edit mode with the mesh selected (Tab key), press 'U' and select 'Smart UV Project'. Then exit edit mode by pressing Tab again. Also we have to specify an image which will be used by Splash as texture, I suggest using the file 'color_map.png' located in the 'data' folder of the source directory, which is very handy for calibrating. To do so, while the mesh is selected, go to the Object panel in the Property view, scroll down to the Splash parameters and select the file for the Texture parameter.

We will now place a virtual camera (which will translate into a projector in the real world) facing the object. You should update the Splash parameters in the Object panel of the Property view, so that the window corresponding to this camera is displayed on the videoprojector. For example if you have two screens on your computer, the second one being the videoprojector, placed next to each other, both with a resolution of 1920x1080, then the window size would be 1920x1080, and the window position would be 1920 on X and 0 on Y. Ideally you would want to deactivate the window decoration so that the windows is fullscreen.

We are now ready to export our scene through the menu File > Export > Export to Splash. The mesh will be automatically exported as an obj file along the configuration file, with an original name such as 'configuration.json'.


### Projector calibration inside Splash
Now is the time to run Splash with our newly created configuration file. To do so, either open Splash with a default configuration file (this will be the case on OSX if you launch the application bundle) and drag&drop the new configuration file onto one of the windows ; or launch Splash in command line with the configuration file as a parameter:

``` bash
splash -o configuration.json
```

Two windows will appear. One is the window you set up previously, appearing on the videoprojector and displaying the box, though not calibrated at all. The other window appears blank, but a simple Ctrl + Tab on it will show the GUI, which will be helpful to go forward. You can navigate through the GUI, the important panel being 'Views'. Open it, and select the camera we set up in Blender (which is subtly named 'Camera'). What is displayed in the 3D view is now exactly what is projected through the videoprojector (well, except for the scale).

Now press Ctrl + W: this switches the view to wireframe. Now we will set seven calibration points. This goes as follows, everything being done inside the GUI view:

- select a vertex on the mesh by left clicking it,
- the selected vertex now has a sphere around it, and a cross appeared in the middle of the view,
- move the cross by pressing Shift and left clicking anywhere in the view,
- while looking at the projection onto the real object, place the cross on the point corresponding to the selected vertex,
- you can move the cross more precisely with the arrow keys,
- repeat for the next vertex. If you selected the wrong vertex, you can delete the selection by pressing Ctrl and left clicking the vertex,
- also, you can update a previously set vertex by re-selecting it.

Once you have set seven vertices, you can ask for Splash to calibrate the camera / videoprojector: press C while hovering the 3D view. You should now see projected onto the real object the wireframe of its virtual counterpart:

![Wireframe projection](./images/realObjectWireframe.jpg)

Switch back to textured view with Ctrl + T, and save the result with Ctrl + S. The calibration is done, and we can now set a video to play onto the box!


### Add some video to play
The final step is to replace the static texture used previously with a film. As there is not yet a Blender importer to help us with that, we will have to fiddle in the configuration file and modify it by hand. It is not very hard to do:

- open the configuration file. It is basically a json file, so it is very easy to go through it,
- find the section name "image_yourObject", yourObject being obviously the name of the object exported from Blender,
- modify its type from "image" to "image_ffmpeg",
- modify the path to the file to read, to point to an existing video file,
- save and reload the configuration file in Splash.

And that's it, you should now see the video playing onto the object, according to the UV coordinates created in Blender. Here I set the same coordinates for all faces of the cube, so that the same video is mapped on each one of them.

![Video on the sides!](./images/realObjectWithVideo.jpg)

There is a lot more to it, as with this method you can calibrate multiple projectors (virtually unlimited), projecting onto multiple objects. The blending between the projectors is computed automatically by pressing Ctrl + B once the calibration of all the projectors is done. It is also possible to feed Splash with a mesh modified in real-time in Blender, using the Splash panel in the 3D View tool shelf.


<a name="shape_placement"></a>
Shape placement example
-----------------------
This example shows an alternative use of Splash, sideways from its original target usage and closer to what can be found in most single projector video-mapping softwares. The idea is to place polygons on a real object directly on the projection, which implies that there is no need to create a precise 3D model of the objets. The downside is that this approach can not handle automatic blending when using multiple projectors. The workflow is as follows:
- place the videoprojector so that all the target objects are inside its cone of projection,
- export from Blender a configuration file,
- open the file in Splash,
- use Blender to create and update polygons in Splash in real-time,
- adapt the UV mapping of these polygons to match the selected video.

![The target](./images/tutorial_shapes/target.jpg) 

### Create and export a configuration file from Blender
Let's say that placing the video-projector is up to the user, and start with the export from Blender. Our goal here is to create a very simple scene which will roughly match the real installation. Once Blender is started, you can delete the light from the default startup scene. Place the camera along the Y axis and make of look toward this same axis. You should get a scene looking like this, from a top-down view:

![Complex scene setup](./images/tutorial_shapes/blender_scene.png)

Considering that the video-projector is connected to the computer, and that both the computer screen and the video-projector have a 1920x1080 resolution, we will set the Splash output. Select the camera, and update the Splash parameters in the corresponding section of the Object panel in the Property view. Then set width and height to 1920 and 1080, and the X and Y positions to 1920 and 0. Also, deactivate the window decoration.

Now comes the specific part. For this example to work, Blender needs to be able to send the mesh of the edited object in real-time to Splash, which in turn will update its display. This is done through the Blender Splash addon, which is able to output one or more meshes through shared memory. The setup is not as complicated as it may seem, as it is mostly a few paths to specify for the exporter to configure everything. First we will make it so Blender outputs the mesh:
- select the cube in Blender (if you deleted it from an automated behavior like I do sometimes, recreate it),
- go the the Splash panel in the Tool Shelf of the 3D View,
- click on "Output selected mesh".

This created a socket file in (by default) /tmp/blenderToSplash_mesh_Cube. We will now set the object parameters so that the Splash configuration file knows about this socket file:
- select the cube,
- go to the Splash parameters in the Object panel of the Property view,
- select "Shmdata" in the Mesh dropdown menu, and enter the previous path in the text box (/tmp/blenderToSplash_mesh_Cube, or another one if you modified the default values),
- select "Video" in the Texture dropdown menu, and select a video (or an image file) for it to play in Splash.

The whole configuration should look like this:

![Asset setup](./images/tutorial_shapes/blender_asset_setup.png)

It's now time to save the Blender file through File > Save, and export the Splash configuration through File > Export > Export to Splash.


### Load the configuration in Splash
This part is really easy. Either drop the newly created configuration file on the Splash window, or load it from the command line:

``` bash
splash -o configuration.json
```

Two windows will appear, one borderless (and fullscreen if set correctly) and another one which will show the GUI when pressing Ctrl + Tab. The most useful command in Splash in this case it the switch from Wireframe to Textured, either using the keyboard shortcuts (Ctrl + W and Ctrl + T) or from the GUI.


### Update the poylgons and their texture coordinates from Blender
Here is the decisive moment. Back in Blender, select the cube and enter Edit mode (press Tab). From there, any modification to the mesh will show up immediately in Splash. The idea here is to place the polygons so that they match the geometry of the objects projected onto, like this:

![Blender polygons](./images/tutorial_shapes/blender_polys.png)
![The polygons](./images/tutorial_shapes/target_with_polys.jpg)

Once the polygons are in place, we have to create the texture coordinates, the easy way being by selecting all the vertices, pressing 'U' and chosing "Unwrap". The result will show up immediately in Splash, and can be tuned to better match the input video. 

![Target mapped!](./images/tutorial_shapes/target_with_mapping.jpg)

With a very simple video of concentric light circle, you can obtain something like this:

![CIRCLES!](./images/tutorial_shapes/projection_result.gif)

Once again, the Blender community has excellent resources regarding modeling in Blender, to help you with the creation of the polygons and even of the videos to project!
