// What the Mac Multiplayer panel remembers between runs: the nickname, the room password last hosted with (so an
// invite sent once stays valid) and named hosts to join again. It is a settings suite of its own
// (~/Library/Preferences/org.ootcoop.mac.plist), so it does not depend on the game app's bundle.
// Passwords are stored there as plain text, readable by this Mac user.
#pragma once

#import <Foundation/Foundation.h>

namespace coop_nxnative {

inline NSString* const kSavedNickname = @"nickname";
inline NSString* const kSavedHostPassword = @"hostPassword";

inline NSUserDefaults* saved_settings(NSString* suite = @"org.ootcoop.mac") {
  return [[NSUserDefaults alloc] initWithSuiteName:suite];
}

// The saved hosts by name, each with "address", "port" and "password". An entry that is not text throughout
// (a hand-edited file) is left out.
inline NSDictionary<NSString*, NSDictionary<NSString*, NSString*>*>* saved_hosts(NSUserDefaults* store) {
  NSMutableDictionary* hosts = [NSMutableDictionary dictionary];
  NSDictionary* raw = [store dictionaryForKey:@"hosts"];
  for (NSString* name in raw) {
    NSDictionary* entry = raw[name];
    if (![entry isKindOfClass:NSDictionary.class]) continue;
    bool text = true;
    for (NSString* key in @[@"address", @"port", @"password"]) {
      text = text && [entry[key] isKindOfClass:NSString.class];
    }
    if (text) hosts[name] = entry;
  }
  return hosts;
}

inline NSArray<NSString*>* saved_host_names(NSUserDefaults* store) {
  return [saved_hosts(store).allKeys sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
}

// Saves or replaces the host of that name. False, and nothing saved, without a name or an address.
inline bool save_host(NSUserDefaults* store, NSString* name, NSString* address, NSString* port,
                      NSString* password) {
  NSCharacterSet* blank = NSCharacterSet.whitespaceAndNewlineCharacterSet;
  name = [name stringByTrimmingCharactersInSet:blank];
  address = [address stringByTrimmingCharactersInSet:blank];
  if (!name.length || !address.length) return false;
  NSMutableDictionary* hosts = [saved_hosts(store) mutableCopy];
  hosts[name] = @{@"address": address, @"port": port ?: @"", @"password": password ?: @""};
  [store setObject:hosts forKey:@"hosts"];
  return true;
}

inline void remove_host(NSUserDefaults* store, NSString* name) {
  NSMutableDictionary* hosts = [saved_hosts(store) mutableCopy];
  [hosts removeObjectForKey:name ?: @""];
  [store setObject:hosts forKey:@"hosts"];
}

}  // namespace coop_nxnative
