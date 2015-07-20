Color calibration
-----------------

Color calibration is done by capturing (automatically) a bunch of photographs of the projected surface, so as to compute a common color and luminance space for all the videoprojectors. Note that Splash must have been compiled with GPhoto support for color calibration to be available. Also, color calibration does not need any geometric calibration to be done yet, although it would not make much sense to have color calibration without geometric calibration.

- Connect a PTP-compatible camera to the computer. The list of compatible cameras can be found [there](http://gphoto.org/proj/libgphoto2/support.php).
- Set the camera in manual mode, chose sensitivity (the lower the better regarding noise) and the aperture (between 1/5.6 and 1/8 to reduce vignetting).
- Open the GUI by pressing 'tab'.
- Go to the Control panel, find the "colorCalibrator" object in the list.
- Set the various options, default values are a good start:
    - colorSamples is the number of samples taken for each channel of each projector,
    - detectionThresholdFactor has an effect on the detection of the position of each projector,
    - equalizeMethod gives the choice between various color balance equalization methods:
        - 0: select a mean color balance of all projectors base balance,
        - 1: select the color balance of the weakest projector,
        - 2: select the color balance which would give the highest global luminance,
    - imagePerHDR sets the number of shots to create the HDR images on which color values will be measured,
    - hdrStep sets the stops between two shots to create an HDR image.
- Press 'O' or click on "Calibrate camera response" in the Base commands panel, to calibrate the camera color response,
- Press 'P' or click on "Calibrate displays / projectors" to launch the projector calibration.

Once done, calibration is automatically activated. It can be turned off by pressing 'L' or by clicking on "Activate correction". If the process went well, the luminance and color balance of the projectors should match more closely. If not, there are a few things to play with:

- Projector detection could have gone wrong. Check in the logs (in the console) that the detected positions make sense. If not, increase or decrease the detectionThresholdFactor and retry.
- The dynamic range of the projectors could be too wide. If so you would notice in the logs that there seem to be a maximum clamping value in the HDR measurements. If so, increase the imagePerHDR value.

While playing with the values, do not hesitate to lower the colorSamples to reduce the calibration time. Once everything seems to run, increase it again to do the final calibration.

Also, do not forget to save the calibration once you are happy with the results!
