//
//  MKShareTool.h
//  AiArts
//
//  Created by shenjie on 2020/9/3.
//  Copyright © 2020 沈旭. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UMShare/UMShare.h>
#import <UMCommon/UMCommon.h>
#import "MKShareModel.h"
#import "AppDelegate.h"
NS_ASSUME_NONNULL_BEGIN

@interface MKShareTool : NSObject
SYNTHESIZE_ARC_SINGLETON_FOR_CLASS_HEADER(MKShareTool)
+ (void)sharePlatformType:(MKShareModel *)shareModel;
- (void)savePhotoLocal :(UIImage *)img;
@end

NS_ASSUME_NONNULL_END
