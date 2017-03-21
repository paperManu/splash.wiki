Installation
------------

### Dependencies
Splash relies on a few libraries to get the job done. These libraries are:

- [OpenGL](http://opengl.org), which should be installed by the graphic driver,
- [FFmpeg](http://ffmpeg.org/) to read video files,
- [GLFW](http://glfw.org) to handle the GL context creation,
- [GLM](http://glm.g-truc.net) to ease matrix manipulation,
- [libshmdata](http://code.sat.qc.ca/redmine/projects/libshmdata) to read video flows from a shared memory,
- [GSL](http://gnu.org/software/gsl) (GNU Scientific Library) to compute calibration,
- [ZMQ](http://zeromq.org) to communicate between the various process involved in a Splash session,
- [portaudio](http://portaudio.com/) to read and output audio,
- [Snappy](https://code.google.com/p/snappy/) to handle Hap codec decompression,
- [GPhoto](http://gphoto.sourceforge.net/) to use a camera for color calibration.

A few more libraries are used as submodules in the git repository:

- [ImGui](https://github.com/ocornut/imgui) to draw the GUI,
- [doctest](https://github.com/onqtam/doctest/) to do some unit testing,
- [Piccante](https://github.com/banterle/piccante) to create HDR images,
- [libltc](http://x42.github.io/libltc/) to read timecodes from an audio input,
- [JsonCpp](http://jsoncpp.sourceforge.net) to load and save the configuration,
- [stb_image](https://github.com/nothings/stb) to read images.

### Compilation and installation

#### Linux

The current release of Splash has currently only been compiled and tested on Ubuntu (version 16.04 and higher) and Mint 18 and higher. The easy way to install it is to get the Debian archive from the [release page](https://github.com/sat-metalab/splash/releases), and install it with :

    sudo apt install <download path>/splash-<version>-Linux.deb

You can also compile Splash by hand, especially if you are curious about its internals or want to tinker with the code (or even, who knows, contribute!). Note that although what follows compiles the develop branch, it is more likely to contain bugs alongside new features / optimizations so if you experience crash you can try with the master branch.

    sudo apt install build-essential git-core subversion cmake automake libtool clang libxrandr-dev libxi-dev
    sudo apt install libglm-dev libgsl0-dev libatlas3-base libzmq3-dev libsnappy-dev libgphoto2-dev
    sudo apt install libglfw3-dev libxinerama-dev libxcursor-dev python3-dev
    sudo apt install libavformat-dev libavcodec-dev libavutil-dev libswscale-dev portaudio19-dev

    git clone git://gitlab.com/sat-metalab/splash
    cd splash
    git submodule update --init
    mkdir -p build && cd build
    cmake ..
    make && sudo make install

You can now try launching Splash:

    splash --help

If you want to have access to realtime scheduling within Splash, you need to create a group "realtime", add yourself to it and set some limits:

    sudo addgroup realtime
    sudo adduser $USER realtime
    sudo cp ./data/config/realtime.conf /etc/security/limits.d/

Then log out and log back in.

If you want to specify some defaults values for the objects, you can set the environment variable SPLASH_DEFAULTS with the path to a file defining default values for given types. An example of such a file can be found in [data/splashrc](https://gitlab.com/sat-metalab/splash/blob/master/data/splashrc)

And that's it, you can move on the the [Walkthrough](./Walkthrough) page.

#### Mac OSX

OSX installation is still a work in progress and has not been extensively tested (far from it!). Also, our current tests have shown that it is far easier to install on OSX version 10.9 or newer, as they switched from libstdc++ (GCC standard library) to libc++ (Clang standard library) as default which seems to solve tedious linking issues.

So, let's start with the installation of the dependencies. Firstly download and install [MacPorts](https://www.macports.org/install.php) or [Homebrew](https://brew.sh), after having installed Xcode Developer Tools and XCode Command Line Developer Tools (from the [Apple Developer website](https://developer.apple.com/downloads)).

The following steps will be using the port command from MacPorts, you may replace it with the brew equivalent if you are more of a Homebrew user. Note that compiling with the Homebrew versions of the libraries has not been tested, so please report issues (and ideally solutions as I do not have a Mac with Homebrew...).

You can now install the command line tools we will need to download and compile the sources:

    sudo port install automake autoconf libtool cmake git pkgconfig

We then install Shmdata, which depends on GStreamer. Note that Shmdata is only needed if you want Splash to communicate with other Shmdata-compatible softwares. If you want to read video files or feed Splash through Syphon, you can skip this step.

    sudo port install gstreamer1 python35
    git clone https://gitlab.com/sat-metalab/shmdata
    cd shmdata
    ./autogen.sh && ./configure
    make && sudo make install
    cd ..

Install all the other dependencies:

    sudo port install gsl zmq glfw glm ffmpeg portaudio snappy

And then grab and install Splash:

    git clone https://gitlab.com/sat-metalab/splash
    cd splash
    git submodule update --init
    mkdir -p build && cd build
    cmake ..
    make && sudo make install

You should now be able to launch Splash:

    splash --help

It is also possible to create an app bundle automatically, the resulting bundle will be placed in the 'osx' subdirectory:

    git clone https://gitlab.com/sat-metalab/splash
    cd splash
    git submodule update --init
    mkdir -p build && cd build
    cmake ..
    make && make package_osx

Remember that it is a very early port to OSX. Please report any issue you encounter!
