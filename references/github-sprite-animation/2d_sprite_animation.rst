Godot 2D sprite animation reference
===================================

Source
------

https://github.com/godotengine/godot-docs/blob/master/tutorials/2d/2d_sprite_animation.rst

Revision
--------

61a9889901f62ee7e301d71f37e5981b0e44a6bf

Relevant notes downloaded from the official documentation

* AnimatedSprite2D can animate individual images or a sprite sheet.
* A sprite sheet is sliced by setting the horizontal and vertical frame counts.
* AnimationPlayer can key the Sprite2D frame property across a fixed duration.
* The documented approach keeps frame timing separate from the source image layout.

This build follows that model with three 12-cell attack strips. The three strips
contain 36 independent PNG cells and are advanced with an explicit frame timer.
