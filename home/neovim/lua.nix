# A plugin together with the Lua that configures it: `lua pkgs.vimPlugins.foo "require('foo').setup()"`.
plugin: config: { inherit plugin config; type = "lua"; }
