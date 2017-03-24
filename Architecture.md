Software architecture
---------------------
As said earlier, Splash was made very modular to handle situations outside the scope of domes. Most of the objects can be created and configured from the configuration file (see next section for the syntax). The most important and useful objects are the following:

- *camera*: a virtual camera, corresponding to a given videoprojector. Its view is rendered in an offscreen buffer.
- *window*: a window is meant to be outputted on a given video output. Usually it is linked to a specific camera.
- *images*: image source, be it static or a video
- *filter*: filters applied to images. The default filter gives standard control over the input, the user can specify his own GLSL shader (see [Filters](./Filters))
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

### blender
This object controls the blending of the Cameras in the Scene it is created in (automatically).

Attributes:

- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- mode: [s] Set the blending mode. Can be 'none', 'once' or 'continuous'

### camera
Links from:

- object

Links to:

- window

Attributes:

- eye: [n, n, n] Set the camera position
- pan: [n, n, n] Move the camera in its focal plane
- frame: [n] If set to 1, draws a frame around the camera
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- setCalibrationPoint: [n, n] Set the 2D projection of a calibration point
- principalPoint: [n, n] Set the principal point of the lens (for lens shifting)
- size: [n, n] Set the render size
- moveTarget: [n, n, n] Move the target by the specified vector
- rotateAroundTarget: [n, n, n] Rotate around the target point by the given Euler angles
- showCameraCount: [n] If set to 1, shows visually the camera count, encoded in binary in RGB (blending has to be activated)
- wireframe: [n] If set to 1, draws all linked objects as wireframes
- 16bits: [n] Set to 1 for the camera to render in 16bits per component (otherwise 8bpc)
- up: [n, n, n] Set the camera up vector
- hide: [n] If set to 1, prevent from drawing this camera
- colorMixMatrix: [v] Set the color correction matrix
- brightness: [n] Set the camera brightness
- displayCalibration: [n] If set to 1, display the calibration points
- weightedCalibrationPoints: [n] If set to 1, calibration points located near the edges are more weight in the calibration
- activateColorLUT: [n] Activate the color lookup table. If set to 2, switches its status
- forward: [n] Move the camera forward along its Z axis
- blendWidth: [n] Set the projectors blending width
- colorLUT: [v] Set the color lookup table
- colorTemperature: [n] Set the color temperature correction
- displayAllCalibrations: [n] If set to 1, display all calibration points from other cameras
- moveCalibrationPoint: [n, n] Move the target calibration point in the 2D projection space
- target: [n, n, n] Set the camera target position
- colorWireframe: [n, n, n, n] Set the color for the wireframe rendering
- addCalibrationPoint: [n, n, n] Add a calibration point at the given position
- removeCalibrationPoint: [n, n, n] Remove the calibration point given its 3D coordinates
- moveEye: [n, n, n] Move the eye by the specified vector
- flashBG: [n] If set to 1, switch background to light gray
- fov: [n] Set the camera field of view
- rotateAroundPoint: [n, n, n, n, n, n] Rotate around a given point by the given Euler angles
- blendPrecision: [n] Set the blending precision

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

- flop: [n] Mirrors the image on the X axis
- srgb: [n] Set to 1 if the image file is stored as sRGB
- file: [s] Image file to load
- benchmark: [n] Set to 1 to resend the image even when not updated
- pattern: [n] Set to 1 to replace the image with a pattern
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- flip: [n] Mirrors the image on the Y axis

### image_ffmpeg
This class reads a video file. As it derives from the image class, it shares all its attributes and behaviors.

Attributes:

- seek: [n] Change the read position in the video file
- flop: [n] Mirrors the image on the X axis
- bufferSize: [n] Set the maximum buffer size for the video (in MB)
- file: [s] Image file to load
- benchmark: [n] Set to 1 to resend the image even when not updated
- pattern: [n] Set to 1 to replace the image with a pattern
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- audioDeviceOutput: [s] Name of the audio device to send the audio to (i.e. Jack writable client)
- flip: [n] Mirrors the image on the Y axis
- srgb: [n] Set to 1 if the image file is stored as sRGB

### image_opencv
This class reads a video capture input, using OpenCV capabilities. As it derives from the image class, it shares all its attributes and behaviors.

Attributes:

- framerate: [n] Set the desired capture framerate
- flop: [n] Mirrors the image on the X axis
- srgb: [n] Set to 1 if the image file is stored as sRGB
- file: [s] Image file to load
- benchmark: [n] Set to 1 to resend the image even when not updated
- pattern: [n] Set to 1 to replace the image with a pattern
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- flip: [n] Mirrors the image on the Y axis
- size: [n, n] Set the desired capture resolution

### image_shmdata
This class reads a video stream from a shmdata socket. As it derives from the image class, it shares all its attributes and behaviors.

Attributes:

- flop: [n] Mirrors the image on the X axis
- srgb: [n] Set to 1 if the image file is stored as sRGB
- file: [s] Image file to load
- benchmark: [n] Set to 1 to resend the image even when not updated
- pattern: [n] Set to 1 to replace the image with a pattern
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- flip: [n] Mirrors the image on the Y axis

### image_gphoto
This class reads images from a gPhoto-compatible camera.

Attributes:

- flop: [n] Mirrors the image on the X axis
- shutterspeed: [n] Set the camera shutter speed
- srgb: [n] Set to 1 if the image file is stored as sRGB
- file: [s] Image file to load
- benchmark: [n] Set to 1 to resend the image even when not updated
- pattern: [n] Set to 1 to replace the image with a pattern
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- aperture: [n] Set the aperture of the lens
- isospeed: [n] Set the ISO value of the camera
- flip: [n] Mirrors the image on the Y axis

### image_v4l2
This class reads frames from a Video4Linux2 compatible input.

Attributes:

- flop: [n] Mirrors the image on the X axis
- pixelFormat: [s] Set the desired output format, either RGB or YUYV
- srgb: [n] Set to 1 if the image file is stored as sRGB
- file: [s] Image file to load
- benchmark: [n] Set to 1 to resend the image even when not updated
- pattern: [n] Set to 1 to replace the image with a pattern
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- flip: [n] Mirrors the image on the Y axis

### mesh
Links from: None

Links to:

- geometry
- object

Attributes:

- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- file: [s] Mesh file to load
- benchmark: [n] Set to 1 to resend the image even when not updated

### mesh_shmdata
As this class derives from the class mesh, it shares all its attributes and behaviors

Links from: None

Links to:

- geometry
- object

Attributes:

- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- file: [s] Mesh file to load
- benchmark: [n] Set to 1 to resend the image even when not updated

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
- position: [n, n, n] Set the object position
- rotation: [n, n, n] Set the object rotation
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- color: [n, n, n, n] Set the object color, if the fill setting is set accordingly
- activateVertexBlending: [n] If set to 1, activate vertex blending
- scale: [n] Set the object scale
- fill: [s] Set the fill type (texture, wireframe, or color). A fourth choice is available: userDefinedFilter. The fragment shader has to be defined manually then. Additional parameters are sent as #define directives to the shader compiler.
- normalExponent: [n] If set to anything but 0.0, set the exponent applied to the normal factor for blending computation

### python
Links to nothing, as a controller it only has to be in a Scene.

Attributes:
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- file: [s] Set the path to the source Python file

### queue
A queue object (which can be seen as a playlist). Allows for queuing multiple media of any available type.

Links from: None

Links to:

- texture
- object
- filter
- window

Attributes:

- seek: [n] Seek through the playlist
- pause: [n] Pause the queue if set to 1
- useClock: [n] Use the master clock if set to 1
- loop: [n] Set whether to loop through the queue or not
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority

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

### sink_shmdata
A sink object which outputs to a shmdata shared memory a raw frame.

Links from: any Texture object

Links to: None

Attributes:
- socket: [s] Socket path to which data is sent
- period: [n] Minimum period (in ms) between consecutive frames
- opened: [n] If true, the sink lets frames through
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- caps: [s] Caps of the sent data
- bufferCount: [n] Number of GPU buffers to use for data download to CPU memory

### sink_shmdata_encoded
A sink object which outputs to a shmdata shared memory an encoded video stream.

Links from: any Texture object

Links to: None

Attributes:

- bitrate: [n] Output encoded video target bitrate
- codecOptions: [s] Codec options as a string following the format: "key1=value1, key2=value2, etc".
Options can be listed with the following terminal command:
$ ffmpeg -h encoder=ENCODER_NAME
- period: [n] Minimum period (in ms) between consecutive frames
- opened: [n] If true, the sink lets frames through
- codec: [s] Desired codec
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- socket: [s] Socket path to which data is sent
- caps: [s] Caps of the sent data
- bufferCount: [n] Number of GPU buffers to use for data download to CPU memory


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

- decorated: [n] If set to 0, the window is drawn without decoration
- swapTestColor: [n, n, n, n] Set the swap test color
- swapInterval: [n] Set the window swap interval
- position: [n, n] Set the window position
- layout: [n] Set the placement of the various input textures
- srgb: [n] If set to 1, the window is drawn in the sRGB color space
- fullscreen: [n] Set the window as fullscreen given the screen index
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- size: [n, n] Set the window dimensions
- gamma: [n] Set the gamma correction for this window
- swapTest: [n] Activate video swap test if set to 1

### warp
Warping object, created automatically when a Camera is connected to a Window.

Links from:

- camera

Links to:

- window

Attributes:

- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- showControlPoint: [n] Show the control point given its index
- showControlLattice: [n] If set to 1, show the control lattice

### world
The *World* is a single object created at launch by Splash. It handles all the inputs and configuration read / write, and dispatches messages and various buffers to all *Scenes*. It is not possible to add another *World* to a Splash session, although it is possible to specify a few attributes in the configuration file.

Links from: None

Links to: None

Attributes:

- sendAllScenes: [s] Send the given message to all Scenes
- forceRealtime: [n] Ask the scheduler to run Splash with realtime priority.
- copyCameraParameters: [s] Copy the camera parameters from the given configuration file (based on camera names)
- replaceObject: [s, s] Replace the given object by an object of the given type, and links the new object to the objects given by the following parameters
- deleteObject: [s] Delete an object given its name
- wireframe: [n] Show all meshes as wireframes if set to 1
- mediaPath: [s] Path to the media files
- saveProject: [s] Save only the configuration of images, textures and meshes
- getAttribute: [s, s] Ask the given object for the given attribute
- getWorldAttribute: [s] Get a World's attribute and send it to the Scenes
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- sceneLaunched: [] Message sent by Scenes to confirm they are running
- pingTest: [n] Activate ping test if set to 1
- forceCoreAffinity: [n] Enforce the World and Scene loops onto their own cores. The thread pool will use the remaining cores.
- loadConfig: [s] Load the given configuration file
- sendToMasterScene: [s] Send the given message to the master Scene
- sendAll: [s, s] Send to the given object in all Scenes the given message (all following arguments)
- logToFile: [n] If set to 1, the process holding the World will try to write log to file
- getAttributeDescription: [s, s] Ask the given object for the description of the given attribute
- save: [] Save the configuration to the current file (or a new one if a name is given as parameter)
- swapTest: [n] Activate video swap test if set to 1
- framerate: [n] Set the refresh rate for the world (no relation to video framerate)
- addObject: [s] Add an object to the scenes
- clockDeviceName: [s] Set the audio device name from which to read the LTC clock signal
- quit: [] Ask the world to quit
- loadProject: [s] Load only the configuration of images, textures and meshes
- flashBG: [n] Switches the background color from black to light grey
- configurationPath: [s] Path to the configuration files
