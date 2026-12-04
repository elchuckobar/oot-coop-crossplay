// The game's side of local co-op on one Mac (local_seat.hpp). nxnative reads controllers only while its window is
// key, and with two games side by side one window is always in the background.
#import <AppKit/AppKit.h>
#import <GameController/GameController.h>
#import <objc/runtime.h>

#include <cstdio>
#include <cstdlib>

#include "local_seat.hpp"

namespace {

NSArray<GCController*>* (*all_controllers)(id, SEL);

NSArray<GCController*>* own_controller(id self, SEL command) {
  return coop_nxnative::seat_controllers(all_controllers(self, command), coop_nxnative::local_seat());
}

NSWindow* game_window() {
  for (NSWindow* window in NSApp.windows) {
    if ([window.contentView isKindOfClass:NSClassFromString(@"DmGameView")]) return window;
  }
  return nil;
}

// Seats 1 and 2 side by side: half the screen wide each, as high as the game's picture (16:9, or the shape
// chosen in nxnative's settings).
void place(NSWindow* window, int seat) {
  if (seat > 2) return;
  const NSRect screen = (window.screen ?: NSScreen.mainScreen).visibleFrame;
  const CGFloat width = screen.size.width / 2;
  const char* chosen = std::getenv("DM_SCREEN_ASPECT");
  const double shape = chosen && std::atof(chosen) > 1 ? std::atof(chosen) : 16.0 / 9;
  NSRect frame = [window frameRectForContentRect:NSMakeRect(0, 0, width, width / shape)];
  frame.origin = NSMakePoint(screen.origin.x + (seat - 1) * width, NSMidY(screen) - frame.size.height / 2);
  [window setFrame:frame display:YES];
}

}  // namespace

__attribute__((constructor)) static void coop_nxnative_local_seat() {
  const int seat = coop_nxnative::local_seat();
  // As the probe itself: only in the game's process, not in the launcher that starts it.
  if (seat < 1 || ![NSProcessInfo.processInfo.processName isEqualToString:@"dmhost"]) return;
  Method controllers = class_getClassMethod(GCController.class, @selector(controllers));
  all_controllers = reinterpret_cast<decltype(all_controllers)>(
      method_setImplementation(controllers, reinterpret_cast<IMP>(own_controller)));
  GCController.shouldMonitorBackgroundEvents = YES;
  std::fprintf(stderr, "[coop-nxnative] local co-op: seat %d has one controller of its own\n", seat);
  NSNotificationCenter* center = NSNotificationCenter.defaultCenter;
  [center addObserverForName:NSWindowDidBecomeKeyNotification object:nil queue:nil usingBlock:^(NSNotification* note) {
    static bool placed = false;
    if (placed || note.object != game_window()) return;
    placed = true;
    place(note.object, seat);
  }];
  // nxnative turns input off when its window is no longer key. Once another app is the active one (the other
  // player's game), it is told the window is key again: the controller plays on, and the keyboard still
  // reaches the active game only.
  [center addObserverForName:NSApplicationDidResignActiveNotification object:nil queue:nil usingBlock:^(NSNotification*) {
    dispatch_async(dispatch_get_main_queue(), ^{
      NSWindow* window = game_window();
      if (!window || NSApp.isActive) return;
      [NSNotificationCenter.defaultCenter postNotificationName:NSWindowDidBecomeKeyNotification object:window];
      std::fprintf(stderr, "[coop-nxnative] local co-op: in the background, the controller plays on\n");
    });
  }];
}
