-- Blood's window library has no folder picker or "Open With" support, so this does both
-- and hands the chosen path to the viewer.
on run
	activate
	try
		set chosen to choose folder with prompt "Choose a folder of images"
	on error number -128
		return
	end try
	view(chosen)
end run

-- Only the first item: the arrow keys reach the rest of its folder.
on open theItems
	view(item 1 of theItems)
end open

on view(theItem)
	set viewer to POSIX path of (path to me) & "Contents/Helpers/Blood Image.app/Contents/MacOS/blood-image"
	set showError to "osascript -e 'on run a' -e 'display alert \"Blood Image\" message (item 1 of a)' -e 'end run' -- \"$err\""
	do shell script "{ err=$(" & quoted form of viewer & " " & quoted form of (POSIX path of theItem) & " 2>&1) || " & showError & "; } >/dev/null 2>&1 &"
end view
