Filter GLSL shader
------------------

__WORK IN PROGRESS__

Things to know:
* uniforms are automatically added as an attribute to the Filter object
* ... except when the name starts with an underscore
* default uniforms are:
    * texture samplers: _tex0, _tex1, ...
    * texture size: _tex0_size, _tex1_size, ...
    * time since epoch: _time
