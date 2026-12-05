#include "saved_hosts.hpp"

#include <cassert>

using namespace coop_nxnative;

int main() {
  @autoreleasepool {
    // A suite of the test's own, emptied at the end: the player's saved hosts are not touched. One name for every
    // run, so the file macOS keeps for it is one file, not one per run. Synthetic addresses only.
    NSString* suite = @"org.ootcoop.mac.test";
    NSUserDefaults* store = saved_settings(suite);
    assert(store);
    [store removePersistentDomainForName:suite];  // what a run that stopped half-way left
    assert(saved_host_names(store).count == 0);
    assert(!save_host(store, @"  ", @"100.64.1.2:27510", @"27510", @"secret"));
    assert(!save_host(store, @"Max", @" ", @"27510", @"secret"));
    assert(saved_host_names(store).count == 0);

    assert(save_host(store, @" Max ", @"100.64.1.2:27510 ", @"27510", @"secret"));
    assert(save_host(store, @"anna", @"192.168.1.10", @"27511", @""));
    assert([saved_host_names(store) isEqualToArray:(@[@"anna", @"Max"])]);
    assert([saved_hosts(store)[@"Max"][@"address"] isEqualToString:@"100.64.1.2:27510"]);
    assert([saved_hosts(store)[@"anna"][@"port"] isEqualToString:@"27511"]);

    // Saving under the same name replaces the entry, and another reader of the suite sees it.
    assert(save_host(store, @"Max", @"100.64.9.9:27510", @"27510", @"other"));
    NSUserDefaults* again = saved_settings(suite);
    assert(saved_host_names(again).count == 2);
    assert([saved_hosts(again)[@"Max"][@"password"] isEqualToString:@"other"]);

    remove_host(store, @"Max");
    assert([saved_host_names(store) isEqualToArray:(@[@"anna"])]);
    remove_host(store, @"nobody");
    assert(saved_host_names(store).count == 1);

    // A hand-edited entry that is not text throughout is left out, not crashed on.
    NSDictionary* anna = saved_hosts(store)[@"anna"];
    [store setObject:@{@"broken": @"text", @"half": @{@"address": @"a", @"port": @7}, @"anna": anna}
              forKey:@"hosts"];
    assert([saved_host_names(store) isEqualToArray:(@[@"anna"])]);

    [store removePersistentDomainForName:suite];
  }
  return 0;
}
