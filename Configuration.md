Configuration
-------------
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
