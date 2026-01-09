//
//  MKFlutterEventChannelStreamHandler.m
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "MKFlutterEventChannelStreamHandler.h"

@implementation MKFlutterEventChannelStreamHandler

#pragma mark - FlutterStreamHandler
- (FlutterError* _Nullable)onListenWithArguments:(id _Nullable)arguments
                                       eventSink:(FlutterEventSink)eventSink {
    self.eventSink = eventSink;
    return nil;
}
 
- (FlutterError* _Nullable)onCancelWithArguments:(id _Nullable)arguments {
    return nil;
}

@end
