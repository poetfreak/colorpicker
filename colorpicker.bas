#lang "fb"

#Include Once "X11/Xlib.bi"
#Include Once "X11/Xutil.bi"
#Include Once "X11/cursorfont.bi"

#inclib "X11"

Dim As Display Ptr dpy = XOpenDisplay(0)
If dpy = 0 Then End

Dim As Window root = XDefaultRootWindow(dpy)
Dim As Cursor pickCursor = XCreateFontCursor(dpy, XC_crosshair)

' Grab the mouse with a crosshair cursor
If XGrabPointer(dpy, root, 0, ButtonPressMask, _
    GrabModeAsync, GrabModeAsync, None, pickCursor, CurrentTime) <> GrabSuccess Then
    End
End If

Dim As XEvent ev

While True
    XNextEvent(dpy, @ev)
    If ev.type = ButtonPress Then
        Dim As XButtonEvent Ptr bev = Cast(XButtonEvent Ptr, @ev)
        If bev->button = Button1 Then

            ' Read pixel under cursor
            Dim As XImage Ptr img = XGetImage(dpy, root, bev->x_root, bev->y_root, 1, 1, AllPlanes, ZPixmap)
            If img <> 0 Then
                Dim As UInteger pixel = img->f.get_pixel(img, 0, 0)
                Dim As UByte r = (pixel Shr 16) And &HFF
                Dim As UByte g = (pixel Shr 8) And &HFF
                Dim As UByte b = pixel And &HFF

                XDestroyImage(img)

                ' Build strings
                Dim As String pickedHex = "#" & Hex(r,2) & Hex(g,2) & Hex(b,2)
                Dim As String pickedRGB = "RGB(" & r & "," & g & "," & b & ")"

                ' Print to stdout (your requested feature)
                Print pickedHex

                ' Copy hex to clipboard
                Shell("printf '" & pickedHex & "' | xclip -selection clipboard")

                ' Notify with both
                Shell("notify-send 'Color in clipboard' '" & pickedHex & "  " & pickedRGB & "'")
            End If

            Exit While
        End If
    End If
Wend

XUngrabPointer(dpy, CurrentTime)
XFreeCursor(dpy, pickCursor)
XCloseDisplay(dpy)
