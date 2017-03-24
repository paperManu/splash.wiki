Python scripting
----------------

Since version 0.4.3, Splash has the ability to be scripted using Python. It allows for the same level of control as the GUI, meaning that all objects types can be modified, created and deleted, except for Scenes due to a current internal limitation. This can be used for adding any kind of control to Splash: a new GUI, a HTTP, Websocket or OSC server, some automation...

There can be as many scripts as desired, and currently they have to be added manually to the configuration file. Inside a Scene configuration, add the following lines (see the [Configuration](./Configuration) page for more details on how to do this):

```
"script" : {
  "type" : "python",
  "file" : "./script.py"
}
```

The script can define three different callbacks:
- splash_init(): called once, initializes the script
- splash_loop(): called at each frame
- splash_stop(): called once, terminates the script

Two examples are included with Splash sources, in the addons/python subdirectory: httpServer.py and repl.py. The second one is of particular interest as it creates a Python console which can be queried at runtime like any other Python console. A configuration example can be found in [data/repl.json](https://gitlab.com/sat-metalab/splash/blob/master/data/repl.json), which uses the scripts located in [addons/python/repl.py](https://gitlab.com/sat-metalab/splash/blob/master/addons/python/repl.py). Load it with Splash, and type the following command to have more information about the Python Splash API:

    help(splash)
