// local_seat.hpp without a controller: stand-ins with the two properties it reads.
#import <Foundation/Foundation.h>

#include <cassert>
#include <cstdio>
#include <cstdlib>

#include "local_seat.hpp"

@interface Pad : NSObject
@property(copy) NSString* vendorName;
@property(strong) id extendedGamepad;
@end
@implementation Pad
@end

static Pad* pad(NSString* name, bool gamepad = true) {
  Pad* made = [Pad new];
  made.vendorName = name;
  made.extendedGamepad = gamepad ? @YES : nil;
  return made;
}

int main() {
  @autoreleasepool {
    using coop_nxnative::seat_controllers;
    Pad* xbox = pad(@"Xbox Wireless Controller");
    Pad* remote = pad(@"Remote", false);
    Pad* first = pad(@"DUALSHOCK 4 Wireless Controller");
    Pad* second = pad(@"DUALSHOCK 4 Wireless Controller");
    NSArray* all = @[xbox, remote, first, second];
    // By name, equal names in the listed order, and nothing without an extended gamepad.
    assert([seat_controllers(all, 1) isEqual:@[first]]);
    assert([seat_controllers(all, 2) isEqual:@[second]]);
    assert([seat_controllers(all, 3) isEqual:@[xbox]]);
    // A seat without a controller gets none.
    assert(seat_controllers(all, 4).count == 0);
    assert(seat_controllers(all, 0).count == 0);
    assert(seat_controllers(@[], 1).count == 0);

    unsetenv("COOP_NXNATIVE_PAD");
    assert(coop_nxnative::local_seat() == 0);
    setenv("COOP_NXNATIVE_PAD", "2", 1);
    assert(coop_nxnative::local_seat() == 2);
    std::puts("local_seat: all checks passed");
  }
  return 0;
}
