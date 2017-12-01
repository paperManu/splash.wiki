Technical information
---------------------

__[Python scripting](#python_scripting)__

__[Filter shader](#filter_shader)__

__[Configuration file structure](#configuration_file_structure)__

__[Software architecture](#software_architecture)__

__[Performance profiling](#performance_profiling)__

<a name="python_scripting"></a>
## Python scripting

Since version 0.4.3, Splash has the ability to be scripted using Python. It allows for the same level of control as the GUI, meaning that all objects types can be modified, created and deleted, except for Scenes due to a current internal limitation. This can be used for adding any kind of control to Splash: a new GUI, a HTTP, Websocket or OSC server, some automation...

There can be as many scripts as desired, and currently they have to be added manually to the configuration file. Inside a Scene configuration, add the following lines (see the [Configuration](#configuration_file_structure) section for more details on how to do this):

```
"script" : {
  "type" : "python",
  "file" : "./script.py"
}
```

A script can be also added when launching Splash, by specifying the script on the command line:

```
$ splash -P script.py config.json -- --pyArg1 value --pyArg2 ...
```

The script can define three different callbacks:
- splash_init(): called once, initializes the script
- splash_loop(): called at each frame
- splash_stop(): called once, terminates the script

Two examples are included with Splash sources, in the addons/python subdirectory: httpServer.py and repl.py. The second one is of particular interest as it creates a Python console which can be queried at runtime like any other Python console. A configuration example can be found in [data/repl.json](https://gitlab.com/sat-metalab/splash/blob/master/data/repl.json), which uses the scripts located in [addons/python/repl.py](https://gitlab.com/sat-metalab/splash/blob/master/addons/python/repl.py). Load it with Splash, and type the following command to have more information about the Python Splash API:

```
$ help(splash)
```

<a name="filter_shader"></a>
## Filter GLSL shader

__WORK IN PROGRESS__

Things to know:
* uniforms are automatically added as an attribute to the Filter object
* ... except when the name starts with an underscore
* default uniforms are:
    * texture samplers: _tex0, _tex1, ...
    * texture size: _tex0_size, _tex1_size, ...
    * time since epoch: _time

<a name="configuration_file_structure"></a>
## Configuration
The configuration is stored in a standard Json file, with the exception that C-style comments are accepted (yay!). It contains at least two sections: one for the *World* configuration, and one for the *Scenes*. Any other object is described in additional sections, one for each *Scene*. As I think that a few examples are far better than any description in this case, here are some typical configuration starting with a very simple one output mapping.

Please not that *surface.obj* would be a 3D mesh representation of the projection surface.

### One output

    {
        // Default encoding for text
        "encoding" : "UTF-8",
    
        "world" : {
            "framerate" : 60
        },
    
        "scenes" : [
            {
                "name" : "local",
                "address" : "localhost",
                "spawn" : 1,
                "display" : 0,
                "swapInterval" : 1
            },
        ],
    
        "local" : {
            "cam" : {
                "type" : "camera",
                "size" : [1920, 1200],
                "eye" : [-2.0, 2.0, 0.3],
                "target" : [0.0, 0.0, 0.5],
                "blendWidth" : 0.05
            },
            "win" : {"type" : "window", "fullscreen" : 1},
    
            "mesh" : {"type" : "mesh", "file" : "surface.obj"},
            "object" : {"type" : "object", "sideness" : 2},
            "image" : {"type" : "image", "file" : "color_map.png", "benchmark" : 0},
    
            "links" : [
                ["mesh", "object"],
                ["image", "object"],
                ["object", "cam"],
                ["cam", "win"]
            ]
        }
    }

---------------

A rapid walkthrough in this configuration:

        "world" : {
            "framerate" : 60
        },

This single attribute sets the framerate of the *World*, corresponding to the maximum frequency at which new video frames will be sent to the *Scene*. It is not really useful in this case as there is only a static image in the configuration, but it does not hurt.

---------------

        "scenes" : [
            {
                "name" : "local",
                "address" : "localhost",
                "spawn" : 1,
                "display" : 0,
                "swapInterval" : 1
            },
        ],

Description of the sole *Scene* in this configuration file, with its name, its address (only "localhost" is accepted for now). See the objects precise description for more information on the other attributes.

---------------

        "local" : {
            "cam" : {
                "type" : "camera",
                "size" : [1920, 1200],
                "eye" : [-2.0, 2.0, 0.3],
                "target" : [0.0, 0.0, 0.5],
                "blendWidth" : 0.05
            },
            "win" : {"type" : "window", "fullscreen" : 1},
    
            "mesh" : {"type" : "mesh", "file" : "surface.obj"},
            "object" : {"type" : "object", "sideness" : 2},
            "image" : {"type" : "image", "file" : "color_map.png", "benchmark" : 0},
    
            "links" : [
                ["mesh", "object"],
                ["image", "object"],
                ["object", "cam"],
                ["cam", "win"]
            ]
        }

This section describes the objects present in the *Scene* named "local". This *Scene* contains a single *camera*, linked to a *window*. An *object* consisting of a *mesh* on which an *image* is mapped is drawn through the *camera*. Also, a *gui* is set.

At the end of this section is a list of all the links between the objects. Note that any *object* is automatically connected to the *gui* of the master *Scene* (i.e. the first one).


### Four outputs, a single *Scene*

    {
        // Default encoding for text
        "encoding" : "UTF-8",
    
        "world" : {
            "framerate" : 300
        },
    
        "scenes" : [
            {
                "name" : "local",
                "address" : "localhost",
                "spawn" : 1,
                "display" : 0,
                "swapInterval" : 0
            }
        ],
    
        "local" : {
            "cam1" : {
                "type" : "camera",
                "size" : [1920, 1200],
                "eye" : [-2.0, 2.0, 0.3],
                "target" : [0.0, 0.0, 0.5],
                "blendWidth" : 0.05,
                "blackLevel" : 0.0
            },
            "cam2" : {
                "type" : "camera",
                "size" : [1920, 1200],
                "eye" : [2.0, -2.0, 0.3],
                "target" : [0.0, 0.0, 0.5],
                "blendWidth" : 0.05,
                "blackLevel" : 0.0
            },
            "cam3" : {
                "type" : "camera",
                "size" : [1920, 1200],
                "eye" : [-2.0, -2.0, 0.3],
                "target" : [0.0, 0.0, 0.5],
                "blendWidth" : 0.05,
                "blackLevel" : 0.0
            },
            "cam4" : {
                "type" : "camera",
                "size" : [1920, 1200],
                "eye" : [2.0, 2.0, -0.5],
                "target" : [0.0, 0.0, 0.5],
                "blendWidth" : 0.05,
                "blackLevel" : 0.0
            },
            "win1" : {"type" : "window", "fullscreen" : 0},
            "win2" : {"type" : "window", "fullscreen" : 1},
            "win3" : {"type" : "window", "fullscreen" : 2},
            "win4" : {"type" : "window", "fullscreen" : 3},
    
            "mesh" : {"type" : "mesh", "file" : "sphere.obj"},
            "object" : {"type" : "object", "sideness" : 2},
            "shmimage" : {"type" : "image_shmdata", "file" : "/tmp/switcher_default_video_video-0"},
    
            "links" : [
                ["mesh", "object"],
                ["object", "cam1"],
                ["object", "cam2"],
                ["object", "cam3"],
                ["object", "cam4"],
                ["shmimage", "object"],
                ["cam1", "win1"],
                ["cam2", "win2"],
                ["cam3", "win3"],
                ["cam4", "win4"]
            ]
        }
    }

---------------

Apart from the number of *cameras* and *windows*, this configuration is very similar to the previous one with the exception of the use of a *image_shmdata* video input, in place of the *image*.

### Four outputs, two *Scenes*

    {
        // Default encoding for text
        "encoding" : "UTF-8",
    
        "world" : {
            "framerate" : 300
        },
    
        "scenes" : [
            {
                "name" : "first",
                "address" : "localhost",
                "spawn" : 1,
                "display" : 0,
                "swapInterval" : 0
            },
            {
                "name" : "second",
                "address" : "localhost",
                "spawn" : 1,
                "display" : 1,
                "swapInterval" : 0
            }
        ],
    
        "first" : {
            "cam1" : {
                "type" : "camera",
                "size" : [1920, 1200],
                "eye" : [-2.0, 2.0, 0.3],
                "target" : [0.0, 0.0, 0.5],
                "blendWidth" : 0.05
            },
            "cam2" : {
                "type" : "camera",
                "size" : [1920, 1200],
                "eye" : [2.0, -2.0, 0.3],
                "target" : [0.0, 0.0, 0.5],
                "blendWidth" : 0.05
            },
            "win1" : {"type" : "window", "fullscreen" : 0},
            "win2" : {"type" : "window", "fullscreen" : 1},
    
            "mesh" : {"type" : "mesh", "file" : "sphere.obj"},
            "object" : {"type" : "object", "sideness" : 2},
            "shmimage" : {"type" : "image_shmdata", "file" : "/tmp/switcher_default_video_video-0"},
    
            "links" : [
                ["mesh", "object"],
                ["object", "cam1"],
                ["object", "cam2"],
                ["shmimage", "object"],
                ["cam1", "win1"],
                ["cam2", "win2"]
            ]
        },
    
        "second" : {
            "cam3" : {
                "type" : "camera",
                "size" : [1920, 1200],
                "eye" : [-2.0, -2.0, 0.3],
                "target" : [0.0, 0.0, 0.5],
                "blendWidth" : 0.05
            },
            "cam4" : {
                "type" : "camera",
                "size" : [1920, 1200],
                "eye" : [2.0, 2.0, -0.5],
                "target" : [0.0, 0.0, 0.5],
                "blendWidth" : 0.05
            },
            "win3" : {"type" : "window", "fullscreen" : 2},
            "win4" : {"type" : "window", "fullscreen" : 3},
    
            "mesh" : {"type" : "mesh", "file" : "sphere.obj"},
            "object" : {"type" : "object", "sideness" : 2},
            "shmimage" : {"type" : "image_shmdata", "file" : "/tmp/switcher_default_video_video-0"},
    
            "links" : [
                ["mesh", "object"],
                ["object", "cam3"],
                ["object", "cam4"],
                ["shmimage", "object"],
                ["cam3", "win3"],
                ["cam4", "win4"]
            ]
        }
    }

---------------

A few notes on this one:

- the attribute "display" is different for both scenes: the first scene will be drawn by GPU 0, the second scene will be by GPU 1 
- currently, you need to set the same parameters for objects shared between scenes (like "mesh", "object" and "shmimage"). If not, the parameters from the last object will be used. You can also set no parameter at all in all scenes but one, except for the type which has to be set everywhere.


<a name="software_architecture"></a>
## Software architecture
As said earlier, Splash was made very modular to handle situations outside the scope of domes. Most of the objects can be created and configured from the configuration file (see next section for the syntax). The most important and useful objects are the following:

- *camera*: a virtual camera, corresponding to a given videoprojector. Its view is rendered in an offscreen buffer.
- *window*: a window is meant to be outputted on a given video output. Usually it is linked to a specific camera.
- *images*: image source, be it static or a video
- *filter*: filters applied to images. The default filter gives standard control over the input, the user can specify his own GLSL shader (see [Filters](#filter_shader))
- *mesh*: a mesh (and its UV mapping) corresponding to the projection surface, described as vertices and uv coordinates.
- *object*: utility class to specify which image will be mapped on which mesh.
- *python*: controller based on a Python script.
- *queue*: allows for creating a timed playlist of video sources.

The other, less useful (but who knows) objects, are usually created automatically when needed. It is still possible to create them by hand if you have some very specific needs (or if you are a control freak):

- *geometry*: intermediary class holding vertex, uv and normal coordinates of a projection surface, to send them to the GPU.
- *shader*: a shader, describing how an object will be drawn.
- *texture*: a texture handles the GPU memory in which image frames are copied.

These various objects are connected together through *links*, which you have to specify (except for automatically created objects obviously). They are managed in the *World* object for all objects which are not related to OpenGL, and in the various *Scene* objects for all the other ones (although non-GL objects are somewhat mirrored in *Scenes*). In a classic configuration, there is one *World* and as many *Scenes* as there are graphic cards. *World* and *Scenes* run in their own process and communicate through shared memories (for now).

### Objects description

This section describes the object types which are of use to the final user. Some other types exist but are meant to be used internally or for testing purposes.

#### blender
This object controls the blending of the Cameras in the Scene it is created in (automatically).

Attributes:

- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- mode: [s] Set the blending mode. Can be 'none', 'once' or 'continuous'

#### camera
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

#### filter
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

#### image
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

#### image_ffmpeg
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

#### image_opencv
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

#### image_shmdata
This class reads a video stream from a shmdata socket. As it derives from the image class, it shares all its attributes and behaviors.

Attributes:

- flop: [n] Mirrors the image on the X axis
- srgb: [n] Set to 1 if the image file is stored as sRGB
- file: [s] Image file to load
- benchmark: [n] Set to 1 to resend the image even when not updated
- pattern: [n] Set to 1 to replace the image with a pattern
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- flip: [n] Mirrors the image on the Y axis

#### image_gphoto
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

#### image_v4l2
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

#### mesh
Links from: None

Links to:

- geometry
- object

Attributes:

- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- file: [s] Mesh file to load
- benchmark: [n] Set to 1 to resend the image even when not updated

#### mesh_shmdata
As this class derives from the class mesh, it shares all its attributes and behaviors

Links from: None

Links to:

- geometry
- object

Attributes:

- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- file: [s] Mesh file to load
- benchmark: [n] Set to 1 to resend the image even when not updated

#### object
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

#### python
Links to nothing, as a controller it only has to be in a Scene.

Attributes:
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- file: [s] Set the path to the source Python file

#### queue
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

#### scene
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

#### sink_shmdata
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

#### sink_shmdata_encoded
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


#### texture_syphon
Only available on OSX. A texture_syphon connects to a [Syphon](http://syphon.v002.info/) shared GPU texture. It derives from the texture class.

Links to:

- object
- window (currently buggy)

Attributes:

- connect \[\["servername" : "name"\], \["appname" : name\]\]: sets the servename, appname or both names of the Syphon source to use. If set to an empty array, it will connect to the first source available. This has to be set otherwise it won't connect to anything.

#### window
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

#### warp
Warping object, created automatically when a Camera is connected to a Window.

Links from:

- camera

Links to:

- window

Attributes:

- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- showControlPoint: [n] Show the control point given its index
- showControlLattice: [n] If set to 1, show the control lattice

#### world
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

<a name="performance_profiling"></a>
## Performance profiling

A header-only profiler has been implemented to measure the time spent in OpenGL operations.
It supports multiple threads and uses a RAII implementation to ease its use. If you want to profile a block of code 
just include the header include/profilerGL.h into your source and call
```
PROFILE("My scope name")
```
every time you want to measure the time spent by the graphics driver in nanoseconds in the current scope.
If you use PROFILE blocks in multiple threads they will be separated appropriately in the processed data. The 
hierarchy of execution scopes is also preserved so as to know which proportion of the time is spent in the current 
scope or in its underlying profiled scopes. All the processing not profiled will be accounted for in the duration of
 the directly higher profiled scope.

Currently, only one format of display is supported: [FlameGraph](https://github.com/brendangregg/FlameGraph). 
Whenever you want to process the profiling data you need to call:
```
ProfilerGL::get().processTimings();
```
This will preprocess the data to sort through the cumulated timings in all profiled scopes. After that to postprocess
 the data for FlameGraph:
```
ProfilerGL::get().processFlamegraph();
```
If you want to flush the data at this point:
```
ProfilerGL::get().clearTimings();
```
Once you have done that just use the FlameGraph to create the browsable graph:
```
flamegraph.pl /tmp/splash_profiling_data_${SCENE_NAME} > /tmp/profiling_data.svg
```
And open the svg with your browser.

To activate profiling, Splash must be compiled with the PROFILE_OPENGL flag activated.

As of yet, there is no way to view the profiling information in the Splash GUI.
