#import <Criollo/Criollo.h>

NS_ASSUME_NONNULL_BEGIN

/// CRHTTPServer that survives connections closing after the server stopped.
///
/// Criollo's -stopListening closes only the listening socket and sets its
/// private isolation queue to nil. Connections that were already accepted stay
/// open; when one of them closes later, -didCloseConnection: calls
/// dispatch_async on the nil (or half-released) queue and crashes with
/// EXC_BAD_ACCESS. This subclass serialises start, stop and connection-close,
/// and ignores close events that arrive while the server is stopped.
@interface EHSSafeHTTPServer : CRHTTPServer
@end

NS_ASSUME_NONNULL_END
