Software architecture
---------------------
As said earlier, Splash was made very modular to handle situations outside the scope of domes. Most of the objects can be created and configured from the configuration file (see next section for the syntax). The most important and useful objects are the following:

- *camera*: a virtual camera, corresponding to a given videoprojector. Its view is rendered in an offscreen buffer.
- *window*: a window is meant to be outputted on a given video output. Usually it is linked to a specific camera.
- *images*: image source, be it static or a video
- *mesh*: a mesh (and its UV mapping) corresponding to the projection surface, described as vertices and uv coordinates.
- *object*: utility class to specify which image will be mapped on which mesh.
- *python*: controller based on a Python script.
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

- displayCalibration: [n] If set to 1, display the calibration points
- forward: [n] Move the camera forward along its Z axis
- size: [n, n] Set the render size
- flashBG: [n] If set to 1, switch background to light gray
- addCalibrationPoint: [n, n, n] Add a calibration point at the given position
- removeCalibrationPoint: [n, n, n] Remove the calibration point given its 3D coordinates
- activateColorLUT: [n] Activate the color lookup table. If set to 2, switches its status
- colorTemperature: [n] Set the color temperature correction
- colorLUT: [v] Set the color lookup table
- moveTarget: [n, n, n] Move the target by the specified vector
- fov: [n] Set the camera field of view
- brightness: [n] Set the camera brightness
- frame: [n] If set to 1, draws a frame around the camera
- blendPrecision: [n] Set the blending precision
- rotateAroundTarget: [n, n, n] Rotate around the target point by the given Euler angles
- colorMixMatrix: [v] Set the color correction matrix
- up: [n, n, n] Set the camera up vector
- displayAllCalibrations: [n] If set to 1, display all calibration points from other cameras
- pan: [n, n, n] Move the camera in its focal plane
- blendWidth: [n] Set the projectors blending width
- principalPoint: [n, n] Set the principal point of the lens (for lens shifting)
- moveEye: [n, n, n] Move the eye by the specified vector
- target: [n, n, n] Set the camera target position
- hide: [n] If set to 1, prevent from drawing this camera
- weightedCalibrationPoints: [n] If set to 1, calibration points located near the edges are more weight in the calibration
- wireframe: [n] If set to 1, draws all linked objects as wireframes
- moveCalibrationPoint: [n, n] Move the target calibration point in the 2D projection space
- 16bits: [n] Set to 1 for the camera to render in 16bits per component (otherwise 8bpc)
- rotateAroundPoint: [n, n, n, n, n, n] Rotate around a given point by the given Euler angles
- setCalibrationPoint: [n, n] Set the 2D projection of a calibration point
- eye: [n, n, n] Set the camera position

### image
This class reads a single image from a given file.

Links from: None

Links to:

- texture
- window

Attributes:

- file: [s] Image file to load
- pattern: [n] Set to 1 to replace the image with a pattern
- benchmark: [n] Set to 1 to resend the image even when not updated
- srgb: [n] Set to 1 if the image file is stored as sRGB
- flip: [n] Mirrors the image on the Y axis
- flop: [n] Mirrors the image on the X axis

### image_ffmpeg
This class reads a video file. As it derives from the image class, it shares all its attributes and behaviors.

Attributes:

- file: [s] Image file to load
- seek: [n] Change the read position in the video file
- pattern: [n] Set to 1 to replace the image with a pattern
- benchmark: [n] Set to 1 to resend the image even when not updated
- srgb: [n] Set to 1 if the image file is stored as sRGB
- flip: [n] Mirrors the image on the Y axis
- flop: [n] Mirrors the image on the X axis

### image_opencv
This class reads a video capture input, using OpenCV capabilities. As it derives from the image class, it shares all its attributes and behaviors.

Attributes:

- size: [n, n] desired capture size (real size may differ)
- framerate: [n] desired capture framerate (may also differ)

### image_shmdata
This class reads a video stream from a shmdata socket. As it derives from the image class, it shares all its attributes and behaviors.

Attributes:

- file: [s] Image file to load
- pattern: [n] Set to 1 to replace the image with a pattern
- benchmark: [n] Set to 1 to resend the image even when not updated
- srgb: [n] Set to 1 if the image file is stored as sRGB
- flip: [n] Mirrors the image on the Y axis
- flop: [n] Mirrors the image on the X axis

### mesh
Links from: None

Links to:

- geometry
- object

Attributes:

- benchmark: [n] Set to 1 to resend the image even when not updated
- file: [s] Mesh file to load

### mesh_shmdata
As this class derives from the class mesh, it shares all its attributes and behaviors

Links from: None

Links to:

- geometry
- object

Attributes:

- benchmark: [n] Set to 1 to resend the image even when not updated
- file: [s] Mesh file to load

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

- sideness: [n] If set to 0 or 1, the object is single-sided. If set to 2, it is double-sided
- rotation: [n, n, n] Set the object rotation
- activateVertexBlending: [n] If set to 1, activate vertex blending
- position: [n, n, n] Set the object position
- color: [n, n, n, n] Set the object color, if the fill setting is set accordingly
- normalExponent: [n] If set to anything but 0.0, set the exponent applied to the normal factor for blending computation
- scale: [n] Set the object scale
- fill: [s] Set the fill type (texture, wireframe or color)

### python
Links to nothing, as a controller it only has to be in a Scene.

Attributes:
- file: [s] Set the path to the source Python file

### scene
A *Scene* is contained in a process and linked to a given GPU. It handles the objects configured in its context, as well as the render loop.

Links from: None

Links to: None

Attributes:

- address: [s] ip address of the scene. Currently only "localhost" is accepted
- blendingResolution: [n] when using blending map (activated for OpenGL < 4.3), this sets its resolution (in pixels)
- display: [n] index of the display for the scene. Usually corresponds to the GPU number.
- spawn: [n] if set to one, the main splash process will spawn the process containing this scene. Otherwise it has to be launched by hand with splash-scene [name]
- name: [s] name of the scene
- swapInterval: [n] if set to:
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

- gamma: [n] Set the gamma correction for this window
- size: [n, n] Set the window dimensions
- swapInterval: [n] Set the window swap interval
- layout: [n] Set the placement of the various input textures
- position: [n, n] Set the window position
- fullscreen: [n] Set the window as fullscreen given the screen index
- swapTestColor: [n, n, n, n] Set the swap test color
- decorated: [n] If set to 0, the window is drawn without decoration
- srgb: [n] If set to 1, the window is drawn in the sRGB color space
- swapTest: [n] Activate video swap test if set to 1

### world
The *World* is a single object created at launch by Splash. It handles all the inputs and configuration read / write, and dispatches messages and various buffers to all *Scenes*. It is not possible to add another *World* to a Splash session, although it is possible to specify a few attributes in the configuration file.

Links from: None

Links to: None

Attributes:

- computeBlending [s]: can be set to "once", "continuous", or anything else to not compute the blending
- framerate [n]: refresh rate of the *World* main loop. Setting a value higher than the display refresh rate may help reduce latency between video input and output.
