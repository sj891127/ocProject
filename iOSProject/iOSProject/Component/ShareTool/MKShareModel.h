//
//  MKShareModel.h
//  AiArts
//
//  Created by shenjie on 2020/9/3.
//  Copyright © 2020 沈旭. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UMShare/UMShare.h>
#import <UMCommon/UMCommon.h>

typedef NS_ENUM(NSInteger, MKShareType) {
    shareWeb,
    shareImg,
};
NS_ASSUME_NONNULL_BEGIN

@interface MKShareModel : NSObject
@property(nonatomic,  assign) UMSocialPlatformType platformType;
@property(nonatomic,  assign) MKShareType shareType;
@property(nonatomic,copy) NSString * title;
@property(nonatomic,copy) NSString * des;
@property(nonatomic,copy) NSString * icon;
@property(nonatomic,copy) NSString * shareWebUrl;
@property(nonatomic,strong) id shareImage;
@end

NS_ASSUME_NONNULL_END
