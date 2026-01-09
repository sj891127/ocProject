//
//  AiPermission.h
//  AiArts
//
//  Created by oucaizi on 2020/9/27.
//  Copyright © 2020 沈旭. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <Photos/PHAsset.h>

typedef NS_ENUM(NSInteger,PermissionType){
    PermissionTypeCamera,
    PermissionTypePhoto
};

NS_ASSUME_NONNULL_BEGIN

@interface Permission : NSObject

+ (void)authPermissionWithType:(PermissionType)type authorized:(void(^)(BOOL grant))grantBlock;

@end

NS_ASSUME_NONNULL_END
