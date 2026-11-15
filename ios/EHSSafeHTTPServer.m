#import "EHSSafeHTTPServer.h"

// Criollo's CRServer_Internal.h is not a public header, so declare the
// private methods this subclass relies on.
@interface CRServer (EHSInternal)
- (void)didCloseConnection:(CRConnection *)connection;
- (nullable dispatch_queue_t)isolationQueue;
@end

@implementation EHSSafeHTTPServer {
  // Recursive because a failed -startListening:... calls -stopListening.
  NSRecursiveLock *_stateLock;
}

- (instancetype)initWithDelegate:(id<CRServerDelegate>)delegate
                   delegateQueue:(dispatch_queue_t)delegateQueue {
  self = [super initWithDelegate:delegate delegateQueue:delegateQueue];
  if (self) {
    _stateLock = [[NSRecursiveLock alloc] init];
  }
  return self;
}

- (BOOL)startListening:(NSError *__autoreleasing *)error
            portNumber:(NSUInteger)portNumber
             interface:(NSString *)interface {
  [_stateLock lock];
  BOOL started = [super startListening:error
                            portNumber:portNumber
                             interface:interface];
  [_stateLock unlock];
  return started;
}

- (void)stopListening {
  [_stateLock lock];
  [super stopListening];
  [_stateLock unlock];
}

- (void)didCloseConnection:(CRConnection *)connection {
  [_stateLock lock];
  // A nil isolation queue means the server was stopped; the connection list
  // it would update is discarded on the next start anyway.
  if ([self isolationQueue] != nil) {
    [super didCloseConnection:connection];
  }
  [_stateLock unlock];
}

@end
