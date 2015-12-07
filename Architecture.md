Software architecture
---------------------
As said earlier, Splash was made very modular to handle situations outside the scope of domes. Most of the objects can be created and configured from the configuration file (see next section for the syntax). The most important and useful objects are the following:

- *camera*: a virtual camera, corresponding to a given videoprojector. Its view is rendered in an offscreen buffer.
- *window*: a window is meant to be outputted on a given video output. Usually it is linked to a specific camera.
- *images*: image source, be it static or a video
- *mesh*: a mesh (and its UV mapping) corresponding to the projection surface, described as vertices and uv coordinates.
- *object*: utility class to specify which image will be mapped on which mesh.
- *queue*: allows for creating a timed playlist of video sources.

The other, less useful (but who knows) objects, are usually created automatically when needed. It is still possible to create them by hand if you have some very specific needs (or if you are a control freak):

- *geometry*: intermediary class holding vertex, uv and normal coordinates of a projection surface, to send them to the GPU.
- *shader*: a shader, describing how an object will be drawn.
- *texture*: a texture handles the GPU memory in which image frames are copied.

These various objects are connected together through *links*, which you have to specify (except for automatically created objects obviously). They are managed in the *World* object for all objects which are not related to OpenGL, and in the various *Scene* objects for all the other ones (although non-GL objects are somewhat mirrored in *Scenes*). In a classic configuration, there is one *World* and as many *Scenes* as there are graphic cards. *World* and *Scenes* run in their own process and communicate through shared memories (for now).

Objects description
-------------------

This section describes the object types which are of use to the final user. Some other types exist but are meant to be used internally or for testing purposes.

### camera
Links from:

- object

Links to:

- window

Attributes:

- activateColorLUT [int]: if set to true, the color look up table will used if present
- blendWidth [float]: width of the blending zone, along the camera borders
- blendPrecision [float]: when using vertex blending (activated with OpenGL >= 4.3), this sets the subdivision level hence blending precision
- blackLevel [float]: minimum value outputted by the camera
- brightness [float]: modify the global brightness of the rendering
- colorTemperature [float]: white point for this camera, in Kelvin (default to 6500.0)
- eye [float, float, float]: position of the camera in the 3D space
- fov [float]: field of view of the camera, in degrees
- principalPoint [float, float]: optical center of the camera, in image coordinates
- size [int, int]: rendering size of the offscreen buffer. Will be updated when connected to a window
- target [float, float, float]: vector indicating the direction of the camera view
- up [float, float, float]: vector of the up direction (used to tilt the view)

The following attributes should not be edited manually:

- calibrationPoints [float array]: list of the calibration points
- colorLUT [float array]: look up table created by the color calibration
- colorMixMatrix [float array]: color mixing matrix created by the color calibration

### image
This class reads a single image from a given file.

Links from: None

Links to:

- texture
- window

Attributes:

- benchmark [int]: if set to anything but 0, the *World* will send the image at every iteration even if the image has not been updated
- file [string]: path to the image file to open
- flip [int]: if set to 1, the image will be mirrored vertically
- flop [int]: if set to 1, the image will be mirrored horizontally
- srgb [int]: if set to anything but 0, the image will be considered to be represented in the sRGB color space

### image_ffmpeg
This class reads a video file. As it derives from the image class, it shares all its attributes and behaviors.

Attributes:

- loop [int]: set whether the video should loop
- pause [int]: set whether the queue should be paused (mostly useful at runtime)
- seek [float]: go to a specific timing in the queue (mostly useful at runtime)
- useClock [int]: set whether the queue should be controled by the synchronization clock

### image_opencv
This class reads a video capture input, using OpenCV capabilities. As it derives from the image class, it shares all its attributes and behaviors.

Attributes:

- size [int, int]: desired capture size (real size may differ)
- framerate [float]: desired capture framerate (may also differ)

### image_shmdata
This class reads a video stream from a shmdata socket. As it derives from the image class, it shares all its attributes and behaviors.

### mesh
Links from: None

Links to:

- geometry
- object

Attributes:

- benchmark [int]: if set to anything but 0, the *World* will send the mesh at every iteration even if the mesh has not been updated
- file [string]: path to the mesh file to read from

### mesh_shmdata
As this class derives from the class mesh, it shares all its attributes and behaviors

Links from: None

Links to:

- geometry
- object

Attributes:

- file [string]: path to the shared memory to read from

### object
Links from:

- texture
- image
- queue
- mesh
- geometry

Links to:

- gui

Attributes:

- color [float, float, float, float]: set the color of the object if "fill" is set to "color"
- fill [string]: if set to:
    - "texture", the object is textured with the linked texture / image
    - "color", the object is colored with the one given by the color attribute
    - "uv", the object is colored according to its texture coordinates
    - "wireframe", the object is displayed as wireframe
    - "window", the object is considered as a window object, with multiple texture input. There is no known reason to use this.
- position [float, float, float]: position of the object in 3D space
- scale [float, float, float]: scale of the object along all three axis
- sideness [int]: if set to:
    - 0, the object is double sided
    - 1, the object is single sided
    - 2, the object is single sided with sides inverted

### queue
A *Queue* holds a list of media and timings, activating each media at a time. It derives class texture, and shares all its attributes and behaviors.

Links from: None

Links to:

- object
- window

Attributes:

- loop [int]: set if the queue should loop at the end
- pause [int]: set whether the queue should be paused (mostly useful at runtime)
- playlist [array]: holds the list of media to play, with their start and end timings. This looks as follows (basic form followed by examples):
    "playlist" : [
        [type (string), file (string), start time (float), end time (float)],
        ["image", "color_map.png", 0.0, 10.0],
        ["image_ffmpeg", "video.avi", 10.0, 30.0]
    ]
- seek [float]: go to a specific timing in the queue (mostly useful at runtime)
- useClock [int]: set whether the queue should be controled by the synchronization clock

### scene
A *Scene* is contained in a process and linked to a given GPU. It handles the objects configured in its context, as well as the render loop.

Links from: None

Links to: None

Attributes:

- address [string]: ip address of the scene. Currently only "localhost" is accepted
- blendingResolution [int]: when using blending map (activated for OpenGL < 4.3), this sets its resolution (in pixels)
- display [int]: index of the display for the scene. Usually corresponds to the GPU number.
- spawn [int]: if set to one, the main splash process will spawn the process containing this scene. Otherwise it has to be launched by hand with splash-scene [name]
- name [string]: name of the scene
- swapInterval [int]: if set to:
    - 0: disables any vSync
    - any positive integer: will wait for as many frames between each window update.
    - any negative integer: tries to use vSync except if render is too slow.


### texture_syphon
Only available on OSX. A texture_syphon connects to a [Syphon](http://syphon.v002.info/) shared GPU texture. It derives from the texture class.

Links to:

- object
- window (currently buggy)

Attributes:

- connect \[\["servername" : "name"\], \["appname" : name\]\]: sets the servename, appname or both names of the Syphon source to use. If set to an empty array, it will connect to the first source available. This has to be set otherwise it won't connect to anything.

### window
A window is an output to a screen.

Links from:

- camera
- gui
- image
- queue
- texture

Links to: None

Attributes:

- decorated [int]: if set to anything but 0, the window will be decorated.
- fullscreen [int]: if set to:
    - -1: disables fullscreen for this window
    - any positive or null integer: tries to set the window to fullscreen on the given screen number
- gamma [float]: exponent to use for the gamma curve.
- layout [int, int, int, int]: specifies how the input textures are ordered. This field is only needed if multiple cameras are connected to a single window, e.g. in the case of a window spanning through multiple projectors.
- position [int, int]: window position in the current display
- size [int, int]: window size
- srgb [int]: if set to anything but 0, sRGB support will be enabled for the window.
- swapInterval [int]: By default, the window swap interval is the same as the scene. If set to:
    - 0: disables any vSync
    - any positive integer: will wait for as many frames between each window update.

### world
The *World* is a single object created at launch by Splash. It handles all the inputs and configuration read / write, and dispatches messages and various buffers to all *Scenes*. It is not possible to add another *World* to a Splash session, although it is possible to specify a few attributes in the configuration file.

Links from: None

Links to: None

Attributes:

- computeBlending [int]: if set to anything but 0, blending will be computed at launch.
- framerate [int]: refresh rate of the *World* main loop. Setting a value higher than the display refresh rate may help reduce latency between video input and output.
