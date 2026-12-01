use AppleScript version "2.4"
use scripting additions
use framework "Foundation"
use framework "AppKit"
use framework "CoreImage"

property runArguments : missing value
property ribbonKernel : missing value
property ribbonImageView : missing value
property animationStartTime : 0.0
property animationTimer : missing value
property imageExtent : missing value

on run
    try
        set runArguments to {libraryPath:(POSIX path of (path to desktop as text)) & "FlowingRibbons.metallib"}
        if my NSThread's isMainThread() as boolean then
            my performDemo:runArguments
        else
            my performSelectorOnMainThread:"performDemo:" withObject:runArguments waitUntilDone:true
        end if
    on error errorMessage number errorNumber
        return "Error: " & errorNumber & ". " & errorMessage
    end try
end run

on applicationShouldTerminateAfterLastWindowClosed:sender
    return true
end applicationShouldTerminateAfterLastWindowClosed:

on performDemo:runArguments
    if (current application's NSThread's isMainThread()) is false then error "Run this script on the main thread."

    set ribbonKernel to createKernel(runArguments's libraryPath)
    set imageExtent to current application's NSMakeRect(0, 0, 900, 900)
    set theApp to current application's NSApplication's sharedApplication()
    theApp's setActivationPolicy:(current application's NSApplicationActivationPolicyRegular)
    theApp's setDelegate:me

    set theWindow to createWindow("Flowing Light Ribbons", 900, 900)
    set ribbonImageView to createImageView(900, 900)
    theWindow's setContentView:ribbonImageView
    theWindow's performSelector:(current application's NSSelectorFromString("center"))
    theWindow's makeKeyAndOrderFront:(missing value)

    set animationStartTime to (current application's NSProcessInfo's processInfo()'s systemUptime()) as real
    my updateFrame:(missing value)
    set animationTimer to current application's NSTimer's scheduledTimerWithTimeInterval:0.033 target:me selector:(current application's NSSelectorFromString("updateFrame:")) userInfo:(missing value) repeats:true
    theApp's performSelector:(current application's NSSelectorFromString("run"))
end performDemo:

on updateFrame:timerSender
    set elapsedTime to ((current application's NSProcessInfo's processInfo()'s systemUptime()) as real) - animationStartTime
    set outputImage to ribbonKernel's applyWithExtent:imageExtent arguments:{elapsedTime}
    if outputImage is missing value then error "Core Image couldn't apply the flowing ribbons kernel."

    set imageRep to current application's NSCIImageRep's imageRepWithCIImage:outputImage
    if imageRep is missing value then error "AppKit couldn't create an image representation from Core Image."

    set frameImage to current application's NSImage's alloc()'s initWithSize:(current application's NSMakeSize(900, 900))
    frameImage's addRepresentation:imageRep
    ribbonImageView's setImage:frameImage
end updateFrame:

on createKernel(libraryPath)
    set libraryURL to current application's NSURL's fileURLWithPath:libraryPath
    set libraryData to current application's NSData's dataWithContentsOfURL:libraryURL
    if libraryData is missing value then error "Couldn't read FlowingRibbons.metallib at " & libraryPath

    set theKernel to current application's CIKernel's kernelWithFunctionName_fromMetalLibraryData_error_("flowingRibbons", libraryData, missing value)
    if theKernel is missing value then error "Core Image couldn't load the flowingRibbons function from FlowingRibbons.metallib."
    return theKernel
end createKernel

on createImageView(width, height)
    set viewFrame to current application's NSMakeRect(0, 0, width, height)
    set imageView to current application's NSImageView's alloc()'s initWithFrame:viewFrame
    imageView's setImageScaling:(current application's NSImageScaleProportionallyUpOrDown)
    return imageView
end createImageView

on createWindow(theTitle, width, height)
    set windowRect to current application's NSMakeRect(0, 0, width, height)
    set styleMask to 11
    set theWindow to current application's NSWindow's alloc()'s initWithContentRect:windowRect styleMask:styleMask backing:(current application's NSBackingStoreBuffered) defer:false
    theWindow's setTitle:theTitle
    return theWindow
end createWindow
