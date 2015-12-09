Installation
------------

### Dependencies
Splash relies on a few libraries to get the job done. These libraries are:

- [OpenGL](http://opengl.org), which should be installed by the graphic driver,
- [GLFW](http://glfw.org) to handle the GL context creation,
- [GLM](http://glm.g-truc.net) to ease matrix manipulation,
- [OpenImageIO](http://www.openimageio.org) to load and manipulate image buffers,
- [libshmdata](http://code.sat.qc.ca/redmine/projects/libshmdata) to read video flows from a shared memory,
- [JsonCpp](http://jsoncpp.sourceforge.net) to load and save the configuration,
- [GSL](http://gnu.org/software/gsl) (GNU Scientific Library) to compute calibration,
- [ZMQ](http://zeromq.org) to communicate between the various process involved in a Splash session,
- [Snappy](https://code.google.com/p/snappy/) to handle Hap codec decompression,
- [GPhoto](http://gphoto.sourceforge.net/) to use a camera for color calibration.

A few more libraries are used as submodules in the git repository:

- [ImGui](https://github.com/ocornut/imgui) to draw the GUI,
- [bandit](https://github.com/joakinkarlsson/bandit) to do some unit testing,
- [Piccante](https://github.com/banterle/piccante) to create HDR images.

### Compilation and installation

#### Linux

Splash has currently only been compiled and tested on Ubuntu (version 14.04 and higher) and Mint 17 and higher. GLFW3, OpenImageIO and ShmData are packaged but not (yet) available in the core of these distributions, thus some additional repositories must be added.

Here are some step by step commands to add these repositories on Ubuntu 14.04:

    sudo apt-add-repository ppa:andrewrk/rucksack
    sudo apt-add-repository ppa:thomas-schiex/blender

    sudo sh -c 'echo "deb http://ppa.launchpad.net/sat-metalab/metalab/ubuntu trusty main" > /etc/apt/sources.list.d/sat-metalab-metalab-trusty.list'
    sudo apt-key adv --keyserver keyserver.ubuntu.com --recv-keys 27D9A33279DF04BB

    sudo apt-get update

And you are done with dependencies. If your distribution is not compatible with packages from Ubuntu, I'm afraid you will have to compile any missing library by hand for the time being... To install Splash from the PPA, type:

    sudo apt-get install splash

And that's it, you can move on the the [Walkthrough](./Walkthrough) page.

You can also compile Splash by hand, especially if you are curious about its internals or want to tinker with the code (or even, who knows, contribute!). Note that although what follows compiles the develop branch, it is more likely to contain bugs alongside new features / optimizations so if you experience crash you can try with the master branch.

    sudo apt-get install build-essential git-core subversion cmake automake libtool clang libxrandr-dev libxi-dev libboost-system-dev
    sudo apt-get install libglm-dev libopenimageio-dev libshmdata-1.0-dev libjsoncpp-dev libgsl0-dev libzmq3-dev libsnappy-dev libgphoto2-dev
    sudo apt-get install libglfw3-dev libxinerama-dev libxcursor-dev
    sudo apt-get install libavformat-dev libavcodec-dev libavutil-dev libswscale-dev portaudio19-dev libltc-dev

    git clone git://github.com/paperManu/splash
    cd splash
    git checkout develop
    git submodule update --init
    ./autogen.sh && ./configure
    make && sudo make install
    sudo ldconfig

You can now try launching Splash:

    splash --help

#### Mac OSX

Before anything, note that you can grab the latest release version of Splash for OSX right [here](https://github.com/paperManu/splash/releases), as an application bundle.

OSX installation is still a work in progress and has not been extensively tested (far from it!). Also, our current tests have shown that it is far easier to install on OSX version 10.9 or newer, as they switched from libstdc++ (GCC standard library) to libc++ (Clang standard library) as default which seems to solve tedious linking issues.

So, let's start with the installation of the dependencies. Firstly download and install [MacPorts](https://www.macports.org/install.php) or [Homebrew](https://brew.sh), after having installed Xcode Developer Tools and XCode Command Line Developer Tools (from the [Apple Developer website](https://developer.apple.com/downloads)).

The following steps will be using the port command from MacPorts, you may replace it with the brew equivalent if you are more of a Homebrew user. Note that compiling with the Homebrew versions of the libraries has not been tested, so please report issues (and ideally solutions as I do not have a Mac with Homebrew...).

You can now install the command line tools we will need to download and compile the sources:

    sudo port install automake autoconf libtool cmake git pkgconfig

Grab and install OpenImageIO, the only library needed by Splash which is not packaged in MacPorts:

    sudo port install tiff openexr libpng boost
    git clone https://github.com/OpenImageIO/oiio
    cd oiio
    git checkout RB-1.6
    mkdir build && cd build
    cmake ..
    make && sudo make install
    cd ..

We then install Shmdata, which depends on GStreamer. Note that Shmdata is only needed if you want Splash to communicate with other Shmdata-compatible softwares. If you want to read video files or feed Splash through Syphon, you can skip this step.

    sudo port install gstreamer1 python34
    git clone https://github.com/nicobou/shmdata
    cd shmdata
    ./autogen.sh && ./configure
    make && sudo make install
    cd ..

Install all the other dependencies:

    sudo port install jsoncpp snappy
    sudo port install gsl zmq cppzmq
    sudo port install glfw glm
    sudo port install ffmpeg

And then grab and install Splash:

    git clone https://github.com/paperManu/splash
    cd splash
    git submodule update --init
    ./autogen.sh && ./configure
    make && sudo make install

You should now be able to launch Splash:

    splash --help

It is also possible to create an app bundle automatically, the resulting bundle will be placed in the 'osx' subdirectory. You need to install a small tool which will take care of bundling the necessary libraries:

    git clone https://github.com/auriamg/macdylibbundler
    cd macdylibbundler
    make && sudo make install
    cd ..
    git clone https://github.com/paperManu/splash
    cd splash
    git submodule update --init
    ./build_osx.sh

Remember that it is a very early port to OSX. Please report any issue you encounter!
