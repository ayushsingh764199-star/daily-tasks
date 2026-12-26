# Land builder

The land and the 98,642 grass clumps are made with **Terrain3D** on a computer. `tools/build_world.gd` sculpts them and `tools/bake_land.gd` turns the result into the plain meshes in `world/land.scn`.

The phone app does not load Terrain3D: its Android support is still experimental, and it crashed the Vulkan driver used for testing. To change the land, move `terrain_3d` back to `addons/`, `land` and the two `.tres` files back to `world/`, and run the two tools.
