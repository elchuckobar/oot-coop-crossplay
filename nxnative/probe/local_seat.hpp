// Two games on one Mac, a player each (crossplay/local-coop-mac.sh): COOP_NXNATIVE_PAD=<seat> gives a game the
// controller of that seat alone. By itself nxnative plays every controller as player 1 of a one-player game.
#pragma once

#import <Foundation/Foundation.h>

#include <cstdlib>

namespace coop_nxnative {

// This game's seat, from 1; 0 without local co-op.
inline int local_seat() {
  const char* seat = std::getenv("COOP_NXNATIVE_PAD");
  return seat ? std::atoi(seat) : 0;
}

// The one controller of a seat: among the controllers a game can read (an extended gamepad), by name and, for
// equal names, in the order macOS lists them. None when the seat has no controller: that player has the keyboard.
inline NSArray* seat_controllers(NSArray* all, NSInteger seat) {
  NSArray* pads = [all filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"extendedGamepad != nil"]];
  pads = [pads sortedArrayWithOptions:NSSortStable usingComparator:^NSComparisonResult(id a, id b) {
    NSString* left = [a valueForKey:@"vendorName"] ?: @"";
    NSString* right = [b valueForKey:@"vendorName"] ?: @"";
    return [left compare:right];
  }];
  return seat >= 1 && seat <= static_cast<NSInteger>(pads.count) ? @[pads[seat - 1]] : @[];
}

}  // namespace coop_nxnative
