# macOS system settings (System Settings, Dock, Finder, trackpad), copied from the
# author's Mac. Only keys that were explicitly set there are listed.
{ ... }:
{
  system.defaults = {
    dock.autohide = true;

    finder = {
      FXPreferredViewStyle = "Nlsv"; # list view
      FXDefaultSearchScope = "SCsp"; # search the previous scope
      NewWindowTarget = "Recents";
      ShowExternalHardDrivesOnDesktop = true;
      ShowHardDrivesOnDesktop = false;
      ShowMountedServersOnDesktop = true;
      ShowRemovableMediaOnDesktop = true;
    };

    trackpad = {
      Clicking = false; # tap to click off
      Dragging = false;
      DragLock = false;
      TrackpadRightClick = true;
      TrackpadThreeFingerDrag = false;
      TrackpadThreeFingerTapGesture = 0;
      TrackpadCornerSecondaryClick = 0;
      FirstClickThreshold = 1;
      SecondClickThreshold = 1;
      ActuateDetents = true;
      ForceSuppressed = false;
      TrackpadMomentumScroll = true;
      TrackpadPinch = true;
      TrackpadRotate = true;
      TrackpadTwoFingerDoubleTapGesture = true;
      TrackpadTwoFingerFromRightEdgeSwipeGesture = 3;
      TrackpadThreeFingerHorizSwipeGesture = 2;
      TrackpadThreeFingerVertSwipeGesture = 2;
      TrackpadFourFingerHorizSwipeGesture = 2;
      TrackpadFourFingerVertSwipeGesture = 2;
      TrackpadFourFingerPinchGesture = 2;
    };

    NSGlobalDomain = {
      AppleInterfaceStyleSwitchesAutomatically = true; # follow day/night
      ApplePressAndHoldEnabled = false; # key repeat instead of accent popup
      AppleShowAllExtensions = true;
      AppleShowScrollBars = "Automatic";
      AppleKeyboardUIMode = 0;
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      NSAutomaticCapitalizationEnabled = true;
      NSAutomaticPeriodSubstitutionEnabled = true;
    };
  };
}
