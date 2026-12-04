# Party Scroll

A WoW Forever addon. Scroll the mouse wheel to cycle your target through your party.

- Wheel down targets the next party member, wheel up the previous one.
- The order is the order your party frames show, top to bottom, yourself included. With the raid-style party frames that is the Edit Mode "Sort By" setting: by role puts the tank first, then the healer, then damage dealers.
- Only active while you are in a group. Solo, the wheel zooms the camera as usual.
- Works in combat.

## Options

Options > AddOns > Party Scroll, or `/partyscroll`.

- **Scroll with**: the mouse wheel alone, or with Shift, Ctrl or Alt held. The plain wheel stops zooming the camera, and stops any action you bound to the wheel, while you are in a group; both come back when you leave it. Nothing in your key bindings is changed.
- **Wrap around**: on, scrolling past the last member goes to the first, and the other way. Off, scrolling stops at the ends.

The same from chat: `/partyscroll plain`, `shift`, `ctrl`, `alt`, `wrap on`, `wrap off`. Choices are saved.

## Limits

- In combat the game does not let an addon read your target. If you click a party member during a fight, the next scroll continues from the last member you scrolled to.
- A member who joins or leaves during combat is picked up when combat ends.
- The wheel still scrolls chat and other windows when the pointer is over them.

## Install

Copy the `PartyScroll` folder into `World of Warcraft\_forever_\Interface\AddOns`, then restart the game.
