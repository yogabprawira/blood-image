# Browse subfolders

**Why:** the viewer only listed images directly inside the opened folder, so photos kept in
subfolders couldn't be reached.

**Approaches considered**
- *Separate folder screen (chosen):* photos keep the whole window, and the viewing screen is unchanged.
  You leave the photo to change folder.
- *Sidebar beside the photo:* faster switching, but less room for photos, and the arrow keys
  would have to serve both the list and the photo.
- *One continuous run through all subfolders:* smallest change, but no way to pick a folder.

**Behaviour**
- A folder with subfolders opens as a list; one with only photos opens on its first photo.
- List: subfolders, then photos, each in name order, hidden ones left out. Up/Down or the wheel
  chooses; Enter or a click opens; Backspace goes up, never above the folder first opened.
- Photo: Left/Right stay in the folder and wrap. Backspace returns to the list on that photo.
- Opening a single photo shows it at once; Backspace lists its folder.
- An empty or unreadable folder shows a message, and the viewer stays open.
- Esc quits from anywhere.
- Links to folders count as folders.

**Not included:** thumbnails (every photo would be decoded up front), search, remembering the last folder.

**Builder's calls:** the list draws only the rows that fit, centred on the selection, because the
app runner doesn't expose scroll positions. The wheel therefore moves the selection.
