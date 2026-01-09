//
//  NSTimer+timer.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSTimer (timer)
+(NSTimer*)scheduledTimerWithTimeInterval:(NSTimeInterval)ti block:(void(^)(void))block userInfo:(id)userInfo repeats:(BOOL)yesOrNo;;
-(void)pauseTimer;
-(void)resumeTimer;
@end

NS_ASSUME_NONNULL_END
