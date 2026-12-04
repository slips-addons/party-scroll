# Party Scroll

A WoW Forever addon. Scroll the mouse wheel to cycle your target through your party.

- Wheel down targets the next party member, wheel up the previous one, wrapping at the ends.
- The order is the order your party frames show, top to bottom, yourself included. With the raid-style party frames that is the Edit Mode "Sort By" setting: by role puts the tank first, then the healer, then damage dealers.
- Only active while you are in a group. Solo, the wheel zooms the camera as usual.
- Works in combat.

## The wheel and the camera

By default the plain wheel is used, so in a group it no longer zooms the camera. To keep zoom, put the cycle on a modifier:

```
/partyscroll shift
```

`plain`, `shift`, `ctrl` or `alt`. `/partyscroll` alone shows the current choice. The choice is saved.

## Limits

- In combat the game does not let an addon read your target. If you click a party member during a fight, the next scroll continues from the last member you scrolled to.
- A member who joins or leaves during combat is picked up when combat ends.
- The wheel still scrolls chat and other windows when the pointer is over them.

## Install

Copy the `PartyScroll` folder into `World of Warcraft\_forever_\Interface\AddOns`, then restart the game.
