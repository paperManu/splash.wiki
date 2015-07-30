Walkthrough
-----------

This section shows two different ways of using Splash through two examples. The first one concentrate on how Splash was meant to be used, which is also the only approach where blending multiple projectors works. The second one shows an alternative usage involving the Blender addon to map an object in a more user-friendly manner, closer to what exists in softwares like MadMapper.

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

We are now ready to export our scene through the manu File > Export > Export to Splash. The mesh will be automatically exported as an obj file along the configuration file, with an original name such as 'configuration.json'.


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
**WIP**
