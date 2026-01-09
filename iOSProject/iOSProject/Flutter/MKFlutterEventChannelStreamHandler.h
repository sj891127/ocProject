//
//  MKFlutterEventChannelStreamHandler.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import <Foundation/Foundation.h>
#import <flutter_boost/FlutterBoost.h>

@interface MKFlutterEventChannelStreamHandler : NSObject <FlutterStreamHandler>

@property (nonatomic, copy) FlutterEventSink  eventSink;

@end
