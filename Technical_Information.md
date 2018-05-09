Technical information
---------------------

__[Default values file](#default_values)__

__[Filter shader](#filter_shader)__

__[Master clock](#master_clock)__

__[Video overlay](#video_overlay)__

__[Python scripting](#python_scripting)__

__[Configuration file structure](#configuration_file_structure)__

__[Software architecture](#software_architecture)__

__[Performance profiling](#performance_profiling)__

<a name="default_values"></a>
## Default values file

It is possible to override the hardcoded default values for the various objects by setting up a default values files. Splash looks for such a file based on the `${SPLASH_DEFAULTS}` environment variable, which should point to a Json file with the correct structure. It is ones responsibility to set this environment variable, for example by specifying it right before running Splash:

```bash
export SPLASH_DEFAULTS="${HOME}/.config/splash"
```

In this example, the configuration file should be located in `${HOME}/.config/splash`, and look like this:

```json
{
  "image_ffmpeg" : {
    "bufferSize" : 4096
  }
}
```

Here, the `bufferSize` parameter of the `image_ffmpeg` type (which is responsible for reading videos) is set to 4096MB by default, overriding the hardcoded value of 512MB. Note that the object type may differ from the type shown in the GUI, please refer to the [documentation](#software_architecture) to find the correct type.

<a name="video_overlay"></a>
## Video overlay

Objects can have multiple images (or videos) linked to them. As of yet there is no blending options, but if the second image has an alpha channel it will be used as a mask to merge the two sources. The alpha channel of the first image is completely discarded.

For still images, it is advised to use the PNG file format. For videos the Hap Alpha codec is the best choice, converted from a sequence of PNG files with transparency. See the [FAQ](./FAQ) for information about how to convert from a PNG sequence to a Hap video file.

To connect an additional image to an object, on the GUI control panel:

* create a new image / image_ffmpeg / image_shmdata
* select the file to play by setting its path in the image attributes
* shift+click on the target object to link the image to it

<a name="python_scripting"></a>
## Python scripting

Splash has the ability to be scripted using Python. It allows for the same level of control as the GUI, meaning that all objects types can be modified, created and deleted, except for Scenes due to a current internal limitation. This can be used for adding any kind of control to Splash: a new GUI, a HTTP, Websocket or OSC server, some automation...

There can be as many scripts as desired. There are two options to add a script to a configuration: in the configuration file, or from the command line.

Inside a Scene configuration, add the following lines (see the [Configuration](#configuration_file_structure) section for more details on how to do this):

```
"script" : {
  "type" : "python",
  "file" : "./script.py"
}
```

Alternatively, to add a script from the command line:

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

### Attributes callbacks

It is possible to set callbacks on Splash objects attributes, which are called whenever the value of this attribute is changed. This is done through two methods: `splash.register_attribute_callback` and `splash.unregister_attribute_callback`. The following script gives a glimpse at how to use them:

```python
def callback(object, attribute):
    print("Modified attribute {} of object {}".format(attribute, object))

# Set the callback and get its id, for the attribute "flip" of object "image"
attribute_id = splash.register_attribute_callback("image", "flip", callback)

# Modify the "flip" attribute of the "image" object. You should see the following:
# Modified attribute flip of object image

# Unregister the attribute
splash.unregister_attribute_callback(attribute_id)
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


<a name="master_clock"></a>
## Master clock

Playback rate can be controlled through a master clock, following the [LTC encoding](https://en.wikipedia.org/wiki/Linear_timecode). The timecode is received through an audio input, which by default is the default audio input of the computer (basically, the line in or the microphone input). The timecode is an audio file which can be generated by a number of softwares, among which [Ardour](https://ardour.org/) and the command line utility [ltcgen](https://github.com/x42/libltc).

Using ltcgen (installed from the sources or from a package), one can create an audio file containing the timecode with the following comand:

```bash
# Generate a 1 minute timecode
ltcgen -t 00:00 -l 00:01:00:00 /tmp/timecode.wav
```

This timecode can be played from another computer which output is connected to the input of the Splash computer. It can also be played locally using the Jack audio server. Ensure that Jack and mplayer are installed:

```bash
sudo apt install jackd mplayer
```

The following commands will run the jackd server, and run mplayer with the previously generated audio file:

```bash
jackd -R -d alsa &
mplayer -ao jack:name=mplayer /tmp/timecode.wav -loop 0
```

Lastly, Splash must be set to read the timecode from Jack instead of the default audio input. To do so, the `clockDeviceName` attribute must be added to the `world` configuration. Open the Splash configuration file, and add it to the `world` section:

```json
{
  ...
  "world" : {
    "clockDeviceName" : "mplayer",
    "framerate" : 30
  }
  ...
}
```

Splash should now receive the timecode from mplayer. As a command line tool, mplayer can be paused with the space bar, and seeked with the arrow keys. In Splash, the current time code can be seen in the `Timings` panel of the GUI.

To terminate the Jack server, type the following command:

```bash
killall jackd
```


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

#### blender - blender

Controls the blending of all the cameras.

Attributes:

- mode: [s] Set the blending mode. Can be 'none', 'once' or 'continuous'
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority


#### camera - camera

Virtual camera which corresponds to a given videoprojector.

Attributes:

- 16bits: [n] Set to 1 for the camera to render in 16bits per component (otherwise 8bpc)
- activateColorLUT: [n] Activate the color lookup table. If set to 2, switches its status
- addCalibrationPoint: [n, n, n] Add a calibration point at the given position
- blendPrecision: [n] Set the blending precision
- blendWidth: [n] Set the projectors blending width
- brightness: [n] Set the camera brightness
- colorLUT: [v] Set the color lookup table
- colorMixMatrix: [v] Set the color correction matrix
- colorTemperature: [n] Set the color temperature correction
- colorWireframe: [n, n, n, n] Set the color for the wireframe rendering
- displayAllCalibrations: [n] If set to 1, display all calibration points from other cameras
- displayCalibration: [n] If set to 1, display the calibration points
- eye: [n, n, n] Set the camera position
- forward: [n] Move the camera forward along its Z axis
- fov: [n] Set the camera field of view
- frame: [n] If set to 1, draws a frame around the camera
- hide: [n] If set to 1, prevent from drawing this camera
- moveCalibrationPoint: [n, n] Move the target calibration point in the 2D projection space
- moveEye: [n, n, n] Move the eye by the specified vector
- moveTarget: [n, n, n] Move the target by the specified vector
- multisampling: [n] Set the sample count for the multisampling antialiasing
- pan: [n, n, n] Move the camera in its focal plane
- principalPoint: [n, n] Set the principal point of the lens (for lens shifting)
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- removeCalibrationPoint: [n, n, n] Remove the calibration point given its 3D coordinates
- rotateAroundPoint: [n, n, n, n, n, n] Rotate around a given point by the given Euler angles
- rotateAroundTarget: [n, n, n] Rotate around the target point by the given Euler angles
- setCalibrationPoint: [n, n] Set the 2D projection of a calibration point
- showAllCalibrationPoints: [n] Switch whether to show all calibration points
- showCameraCount: [n] If set to 1, shows visually the camera count, encoded in binary in RGB (blending has to be activated)
- size: [n, n] Set the render size
- target: [n, n, n] Set the camera target position
- up: [n, n, n] Set the camera up vector
- weightedCalibrationPoints: [n] If set to 1, calibration points located near the edges are more weight in the calibration
- wireframe: [n] If set to 1, draws all linked objects as wireframes


#### filter - filter

Filter applied to textures. The default filter allows for standard image manipulation, the user can set his own GLSL shader.

Attributes:

- fileFilterSource: [s] Set the fragment shader source for the filter from a file
- filterSource: [s] Set the fragment shader source for the filter
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority


#### geometry - Geometry

Intermediary object holding vertices, UV and normal coordinates of a projection surface.

Attributes:

- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority


#### image - image

Static image read from a file.

Attributes:

- benchmark: [n] Set to 1 to resend the image even when not updated
- file: [s] Image file to load
- flip: [n] Mirrors the image on the Y axis
- flop: [n] Mirrors the image on the X axis
- pattern: [n] Set to 1 to replace the image with a pattern
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- srgb: [n] Set to 1 if the image file is stored as sRGB


#### image_ffmpeg - video

Image object reading frames from a video file.

Attributes:

- audioDeviceOutput: [s] Name of the audio device to send the audio to (i.e. Jack writable client)
- benchmark: [n] Set to 1 to resend the image even when not updated
- bufferSize: [n] Set the maximum buffer size for the video (in MB)
- file: [s] Image file to load
- flip: [n] Mirrors the image on the Y axis
- flop: [n] Mirrors the image on the X axis
- pattern: [n] Set to 1 to replace the image with a pattern
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- seek: [n] Change the read position in the video file
- srgb: [n] Set to 1 if the image file is stored as sRGB
- trim: [n, n] Trim the video by setting the start and end times


#### image_gphoto - digital camera

Image object reading from from a GPhoto2 compatible camera.

Attributes:

- aperture: [n] Set the aperture of the lens
- benchmark: [n] Set to 1 to resend the image even when not updated
- file: [s] Image file to load
- flip: [n] Mirrors the image on the Y axis
- flop: [n] Mirrors the image on the X axis
- isospeed: [n] Set the ISO value of the camera
- pattern: [n] Set to 1 to replace the image with a pattern
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- shutterspeed: [n] Set the camera shutter speed
- srgb: [n] Set to 1 if the image file is stored as sRGB


#### image_shmdata - video through shared memory

Image object reading frames from a Shmdata shared memory.

Attributes:

- benchmark: [n] Set to 1 to resend the image even when not updated
- file: [s] Image file to load
- flip: [n] Mirrors the image on the Y axis
- flop: [n] Mirrors the image on the X axis
- pattern: [n] Set to 1 to replace the image with a pattern
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- srgb: [n] Set to 1 if the image file is stored as sRGB


#### image_v4l2 - Video4Linux2 input device

Image object reading frames from a Video4Linux2 compatible input.

Attributes:

- benchmark: [n] Set to 1 to resend the image even when not updated
- file: [s] Image file to load
- flip: [n] Mirrors the image on the Y axis
- flop: [n] Mirrors the image on the X axis
- index: [n] Set the input index for the selected V4L2 capture device
- pattern: [n] Set to 1 to replace the image with a pattern
- pixelFormat: [s] Set the desired output format, either RGB or YUYV
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- srgb: [n] Set to 1 if the image file is stored as sRGB


#### mesh - mesh from obj file

Mesh (vertices and UVs) describing a projection surface, read from a .obj file.

Attributes:

- benchmark: [n] Set to 1 to resend the image even when not updated
- file: [s] Mesh file to load
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority


#### mesh_shmdata - mesh through shared memory

Mesh object reading data from a Shmdata shared memory.

Attributes:

- benchmark: [n] Set to 1 to resend the image even when not updated
- file: [s] Mesh file to load
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority


#### object - object

Utility class used for specify which image is mapped onto which mesh.

Attributes:

- activateVertexBlending: [n] If set to 1, activate vertex blending
- color: [n, n, n, n] Set the object color, if the fill setting is set accordingly
- fill: [s] Set the fill type (texture, wireframe, or color). A fourth choice is available: userDefinedFilter. The fragment shader has to be defined manually then. Additional parameters are sent as #define directives to the shader compiler.
- normalExponent: [n] If set to anything but 0.0, set the exponent applied to the normal factor for blending computation
- position: [n, n, n] Set the object position
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- rotation: [n, n, n] Set the object rotation
- scale: [n] Set the object scale
- sideness: [n] Set the side culling for the object: 0 for double sided, 1 for front-face visible, 2 for back-face visible


#### queue - video queue

Allows for creating a timed playlist of image sources.

Attributes:

- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority


#### sink - sink a texture to a host buffer

Get the texture content to a host buffer. Only used internally.

Attributes:

- bufferCount: [n] Number of GPU buffers to use for data download to CPU memory
- framerate: [n] Maximum framerate, additional frames are dropped
- opened: [n] If true, the sink lets frames through
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority


#### sink_shmdata - sink a texture to shmdata file

Outputs connected texture to a Shmdata shared memory.

Attributes:

- bufferCount: [n] Number of GPU buffers to use for data download to CPU memory
- caps: [s] Caps of the sent data
- framerate: [n] Maximum framerate, additional frames are dropped
- opened: [n] If true, the sink lets frames through
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- socket: [s] Socket path to which data is sent


#### sink_shmdata_encoded - sink a texture as an encoded video to shmdata file

Outputs texture as a compressed frame to a Shmdata shared memory.

Attributes:

- bitrate: [n] Output encoded video target bitrate
- bufferCount: [n] Number of GPU buffers to use for data download to CPU memory
- caps: [s] Caps of the sent data
- codec: [s] Desired codec
- codecOptions: [s] Codec options as a string following the format: "key1=value1, key2=value2, etc".
Options can be listed with the following terminal command:
$ ffmpeg -h encoder=ENCODER_NAME
- framerate: [n] Maximum framerate, additional frames are dropped
- opened: [n] If true, the sink lets frames through
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- socket: [s] Socket path to which data is sent


#### texture_image - texture image

Texture object created from an Image object.

Attributes:

- clampToEdge: [n] If set to 1, clamp the texture to the edge
- filtering: [n] Activate the mipmaps for this texture
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- size: [n, n] Change the texture size


#### virtual_probe - virtual probe to simulate a virtual projection surface

Virtual screen used to simulate a virtual projection surface.

Attributes:

- position: [n, n, n] Set the virtual probe position
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- projection: [s] Projection type, can be equirectangular or spherical
- rotation: [n, n, n] Set the virtual probe rotation
- size: [n, n] Set the render size
- sphericalFov: [n] Field of view for the spherical projection


#### warp - warp

Warping object, allows for deforming the output of a Camera.

Attributes:

- patchResolution: [n] Set the Bezier patch final resolution
- patchSize: [n, n] Set the Bezier patch control resolution
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- showControlLattice: [n] If set to 1, show the control lattice
- showControlPoint: [n] Show the control point given its index


#### window - window

Window object, set to be shown on one or multiple physical outputs.

Attributes:

- decorated: [n] If set to 0, the window is drawn without decoration
- gamma: [n] Set the gamma correction for this window
- layout: [n] Set the placement of the various input textures
- position: [n, n] Set the window position
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- size: [n, n] Set the window dimensions
- srgb: [n] If set to 1, the window is drawn in the sRGB color space
- swapInterval: [n] Set the window swap interval
- swapTest: [n] Activate video swap test if set to 1
- swapTestColor: [n, n, n, n] Set the swap test color


#### world - None

Attributes:

- addObject: [s] Add an object to the scenes
- clockDeviceName: [s] Set the audio device name from which to read the LTC clock signal
- configurationPath: [s] Path to the configuration files
- copyCameraParameters: [s] Copy the camera parameters from the given configuration file (based on camera names)
- deleteObject: [s] Delete an object given its name
- forceRealtime: [n] Ask the scheduler to run Splash with realtime priority.
- framerate: [n] Set the minimum refresh rate for the world (adapted to video framerate)
- getAttribute: [s, s] Ask the given object for the given attribute
- getAttributeDescription: [s, s] Ask the given object for the description of the given attribute
- getWorldAttribute: [s] Get a World's attribute and send it to the Scenes
- link: [s, s] Link the two given objects
- loadConfig: [s] Load the given configuration file
- loadProject: [s] Load only the configuration of images, textures and meshes
- logToFile: [n] If set to 1, the process holding the World will try to write log to file
- mediaPath: [s] Path to the media files
- pingTest: [n] Activate ping test if set to 1
- priorityShift: [n] Shift to the default rendering priority value, for those cases where two objects should be rendered in a specific order. Higher value means lower priority
- quit: [] Ask the world to quit
- replaceObject: [s, s] Replace the given object by an object of the given type, and links the new object to the objects given by the following parameters
- save: [] Save the configuration to the current file (or a new one if a name is given as parameter)
- saveProject: [s] Save only the configuration of images, textures and meshes
- sceneLaunched: [] Message sent by Scenes to confirm they are running
- sendAll: [s, s] Send to the given object in all Scenes the given message (all following arguments)
- sendAllScenes: [s] Send the given message to all Scenes
- sendToMasterScene: [s] Send the given message to the master Scene
- swapTest: [n] Activate video swap test if set to 1
- unlink: [s, s] Unlink the two given objects
- wireframe: [n] Show all meshes as wireframes if set to 1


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
