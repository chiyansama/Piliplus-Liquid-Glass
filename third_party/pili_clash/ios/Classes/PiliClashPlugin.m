#import "PiliClashPlugin.h"

// 由 go/main.go 导出
extern char *PiliClashCall(char *method, char *arg);
extern void PiliClashFree(char *ptr);

@implementation PiliClashPlugin

+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar> *)registrar {
  FlutterMethodChannel *channel =
      [FlutterMethodChannel methodChannelWithName:@"pili_clash"
                                  binaryMessenger:[registrar messenger]];
  [registrar addMethodCallDelegate:[[PiliClashPlugin alloc] init] channel:channel];
}

- (void)handleMethodCall:(FlutterMethodCall *)call result:(FlutterResult)result {
  NSString *method = call.method;
  NSString *arg = [call.arguments isKindOfClass:[NSString class]] ? call.arguments : @"";
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
    char *out = PiliClashCall((char *)method.UTF8String, (char *)arg.UTF8String);
    NSString *reply = [NSString stringWithUTF8String:out];
    PiliClashFree(out);
    dispatch_async(dispatch_get_main_queue(), ^{
      result(reply);
    });
  });
}

@end
