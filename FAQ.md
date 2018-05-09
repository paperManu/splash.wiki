This section lists a few best practices and gotchas regarding Splash and its calibration.

__[Preferred codecs](#preferred_codecs)__

__[Best practices](#best_practices)__

__[Troubleshooting](#troubleshooting)__

-----------------------------------------------

<a name="preferred_codecs"></a>
## Preferred codecs

Splash has been built to handled very large video feeds, but not all video codecs can manage high resolution files correctly. Internally, Splash uses [FFmpeg](http://ffmpeg.org/) to read the video files. The suggested codecs, based on the resolution, are the following:

| Max. resolution  | MJPEG | HapQ | HapAlpha | Hap |
|------------------|-------|------|----------|-----|
| 3072x3072 @ 30Hz |   OK  |  OK  | OK       | OK  |
| 4096x4096 @ 30Hz |       |  OK  | OK       | OK  |
| Anything higher  |       |      | OK       | OK  |

Note that all these codecs have no inter-frame compression. This does not mean that codecs with inter-frame compression can not be read, but the listed codecs have the best performances for very high resolutions videos. Also, codecs with inter-frame compression are not tested and some issues can arise with these.

To convert your existing video files to one of these codecs, it is suggested to use [FFmpeg](https://ffmpeg.org). In the following commands, replace ${INPUT_FILE} and ${OUTPUT_FILE} with the source video file name and the output video file name.

```bash
ffmpeg -i ${INPUT_FILE} -c:v mjpeg -c:a copy ${OUTPUT_FILE}
ffmpeg -i ${INPUT_FILE} -c:v hap -format hap_q -chunks 8 -c:a copy ${OUTPUT_FILE}
ffmpeg -i ${INPUT_FILE} -c:v hap -format hap_alpha -chunks 8 -c:a copy ${OUTPUT_FILE}
ffmpeg -i ${INPUT_FILE} -c:v hap -format hap -chunks 8 -c:a copy ${OUTPUT_FILE}
```

-----------------------------------------------

<a name="best_practices"></a>
## Best practices

- Splash is designed with real-world scale in mind: it is strongly advised to use the meter as the unit for the 3D models, to prevent issues with near or far clipping.
- The basis used in Splash is so that the XY plane is horizontal, and the Z axis is vertical. The 3D models should be exported with this basis to prevent navigation issues while calibrating.
- For performance reasons, it is strongly advised to use no more than one window for each graphic card. Each additional window implies some context switching, which degrades performances.


-----------------------------------------------

<a name="troubleshooting"></a>
## Troubleshooting

### Installation

- _Compilation fails although I have followed closely the build instructions_: the most obvious reason is that you did not install the OpenGL drivers for your graphic card. You can do it with the following commands:
    - Nvidia graphic card:

        ```bash
        sudo apt install nvidia-cuda-toolkit
        ```

    - AMD or Intel card: 

        ```bash
        sudo apt-add-repository ppa:oibaf/graphics-drivers
        sudo apt update
        sudo apt install mesa
        ``` 

### Crash
- _Splash closes at startup with the following message_:

    ```bash
    splash: pcm.c:2757: snd_pcm_area_copy: Assertion `src < dst || src >= dst + bytes' failed.
    Aborted (core dumped)
    ```

  _Solution_:
  This issue is related to a bug in Alsa / PulseAudio (see [this post](https://www.google.com/accounts/AccountChooser?Email=edurand@sat.qc.ca&continue=https://apps.google.com/user/hub)). It can be solved simply by updated your system.

### Usage

- _I launch Splash and I cannot see any GUI_: the GUI is hidden by default, the shortcut to show it is __ctrl+Tab__. Note that if no specific GUI window has been set, the GUI will be accessible from the first window created.
- _I cannot see any image on my 3D model_: for the image to be projected correctly, the 3D model needs to have some texture coordinates set (also known as UV coordinates). The texture coordinates can be added from the 3D modeling software you used to create the model (i.e. Blender).
- _I can load images, but I get errors when I load videos_: be sure to change the media type to `video` before trying to load a video. This can be done in the Media panel.
- _Splash keeps complaining about 'No protocol specified', and GLFW is unable to initialize'_: if you are on Ubuntu 17.10, Wayland is running alongside Xorg when using a window manager which does not support Wayland. You need to force the display server ID, using the -S option of Splash (see ```splash --help```)
