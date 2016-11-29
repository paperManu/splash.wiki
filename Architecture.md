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

- colorMixMatrix: [v] Set the color correction matrix
- rotateAroundTarget: [n, n, n] Rotate around the target point by the given Euler angles
- colorLUT: [v] Set the color lookup table
- blendWidth: [n] Set the projectors blending width
- activateColorLUT: [n] Activate the color lookup table. If set to 2, switches its status
- displayAllCalibrations: [n] If set to 1, display all calibration points from other cameras
- target: [n, n, n] Set the camera target position
- eye: [n, n, n] Set the camera position
- setCalibrationPoint: [n, n] Set the 2D projection of a calibration point
- addCalibrationPoint: [n, n, n] Add a calibration point at the given position
- weightedCalibrationPoints: [n] If set to 1, calibration points located near the edges are more weight in the calibration
- colorTemperature: [n] Set the color temperature correction
- frame: [n] If set to 1, draws a frame around the camera
- 16bits: [n] Set to 1 for the camera to render in 16bits per component (otherwise 8bpc)
- principalPoint: [n, n] Set the principal point of the lens (for lens shifting)
- up: [n, n, n] Set the camera up vector
- forward: [n] Move the camera forward along its Z axis
- moveCalibrationPoint: [n, n] Move the target calibration point in the 2D projection space
- pan: [n, n, n] Move the camera in its focal plane
- flashBG: [n] If set to 1, switch background to light gray
- moveEye: [n, n, n] Move the eye by the specified vector
- hide: [n] If set to 1, prevent from drawing this camera
- wireframe: [n] If set to 1, draws all linked objects as wireframes
- displayCalibration: [n] If set to 1, display the calibration points
- colorWireframe: [n, n, n, n] Set the color for the wireframe rendering
- removeCalibrationPoint: [n, n, n] Remove the calibration point given its 3D coordinates
- blendPrecision: [n] Set the blending precision
- size: [n, n] Set the render size
- fov: [n] Set the camera field of view
- moveTarget: [n, n, n] Move the target by the specified vector
- brightness: [n] Set the camera brightness
- rotateAroundPoint: [n, n, n, n, n, n] Rotate around a given point by the given Euler angles

### filter
This class applies a filtering shader on the input image or texture.

Links from:

- image
- texture

Links to:

- object

Attributes:

- contrast: [n] Set the contrast for the linked texture
- blackLevel: [n] Set the black level for the linked texture
- colorTemperature: [n] Set the color temperature correction for the linked texture
- 16bits: [n] Set to 1 for the filter to be rendered in 16bits per component (otherwise 8bpc)
- saturation: [n] Set the saturation for the linked texture
- invertChannels: [n] Invert red and blue channels
- brightness: [n] Set the brightness for the linked texture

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
- flop: [n] Mirrors the image on the X axis
- pattern: [n] Set to 1 to replace the image with a pattern
- srgb: [n] Set to 1 if the image file is stored as sRGB
- flip: [n] Mirrors the image on the Y axis
- bufferSize: [n] Set the maximum buffer size for the video (in MB)
- benchmark: [n] Set to 1 to resend the image even when not updated
- seek: [n] Change the read position in the video file

### image_opencv
This class reads a video capture input, using OpenCV capabilities. As it derives from the image class, it shares all its attributes and behaviors.

Attributes:

- file: [s] Image file to load
- flop: [n] Mirrors the image on the X axis
- pattern: [n] Set to 1 to replace the image with a pattern
- size: [n, n] Set the desired capture resolution
- srgb: [n] Set to 1 if the image file is stored as sRGB
- flip: [n] Mirrors the image on the Y axis
- framerate: [n] Set the desired capture framerate
- benchmark: [n] Set to 1 to resend the image even when not updated

### image_shmdata
This class reads a video stream from a shmdata socket. As it derives from the image class, it shares all its attributes and behaviors.

Attributes:

- file: [s] Image file to load
- flop: [n] Mirrors the image on the X axis
- benchmark: [n] Set to 1 to resend the image even when not updated
- srgb: [n] Set to 1 if the image file is stored as sRGB
- flip: [n] Mirrors the image on the Y axis
- pattern: [n] Set to 1 to replace the image with a pattern

### image_gphoto
This class reads images from a gPhoto-compatible camera.

Attributes:

- file: [s] Image file to load
- flop: [n] Mirrors the image on the X axis
- shutterspeed: [n] Set the camera shutter speed
- srgb: [n] Set to 1 if the image file is stored as sRGB
- pattern: [n] Set to 1 to replace the image with a pattern
- isospeed: [n] Set the ISO value of the camera
- aperture: [n] Set the aperture of the lens
- flip: [n] Mirrors the image on the Y axis
- benchmark: [n] Set to 1 to resend the image even when not updated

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

- scale: [n] Set the object scale
- position: [n, n, n] Set the object position
- normalExponent: [n] If set to anything but 0.0, set the exponent applied to the normal factor for blending computation
- activateVertexBlending: [n] If set to 1, activate vertex blending
- color: [n, n, n, n] Set the object color, if the fill setting is set accordingly
- sideness: [n] If set to 0 or 1, the object is single-sided. If set to 2, it is double-sided
- fill: [s] Set the fill type (texture, wireframe, or color). A fourth choice is available: userDefinedFilter. The fragment shader has to be defined manually then.
- rotation: [n, n, n] Set the object rotation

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

- srgb: [n] If set to 1, the window is drawn in the sRGB color space
- fullscreen: [n] Set the window as fullscreen given the screen index
- layout: [n] Set the placement of the various input textures
- position: [n, n] Set the window position
- size: [n, n] Set the window dimensions
- swapInterval: [n] Set the window swap interval
- decorated: [n] If set to 0, the window is drawn without decoration
- swapTestColor: [n, n, n, n] Set the swap test color
- gamma: [n] Set the gamma correction for this window
- swapTest: [n] Activate video swap test if set to 1

### world
The *World* is a single object created at launch by Splash. It handles all the inputs and configuration read / write, and dispatches messages and various buffers to all *Scenes*. It is not possible to add another *World* to a Splash session, although it is possible to specify a few attributes in the configuration file.

Links from: None

Links to: None

Attributes:

- quit: [] Ask the world to quit
- addObject: [s] Add an object to the scenes
- sendAll: [s, s] Send to the given object in all Scenes the given message (all following arguments)
- replaceObject: [s, s] Replace the given object by an object of the given type, and links the new object to the objects given by the following parameters
- save: [] Save the configuration to the current file (or a new one if a name is given as parameter)
- mediaPath: [s] Path to the media files
- forceRealtime: [n] Ask the scheduler to run Splash with realtime priority.
- clockDeviceName: [s] Set the audio device name from which to read the LTC clock signal
- framerate: [n] Set the refresh rate for the world (no relation to video framerate)
- computeBlending: [s] Ask for blending computation. Parameter can be: once, continuous, or anything else to deactivate blending
- getAttributeDescription: [s, s] Ask the given object for the description of the given attribute
- wireframe: [n] Show all meshes as wireframes if set to 1
- copyCameraParameters: [s] Copy the camera parameters from the given configuration file (based on camera names)
- sendAllScenes: [s] Send the given message to all Scenes
- swapTest: [n] Activate video swap test if set to 1
- configurationPath: [s] Path to the configuration files
- getAttribute: [s, s] Ask the given object for the given attribute
- loadConfig: [s] Load the given configuration file
- deleteObject: [s] Delete an object given its name
- pong: [s] Answer to ping
- forceCoreAffinity: [n] Enforce the World and Scene loops onto their own cores. The thread pool will use the remaining cores.
- loadProject: [s] Load only the configuration of images, textures and meshes
- sendToMasterScene: [s] Send the given message to the master Scene
- saveProject: [s] Save only the configuration of images, textures and meshes
- sceneLaunched: [] Message sent by Scenes to confirm they are running
- flashBG: [n] Switches the background color from black to light grey
