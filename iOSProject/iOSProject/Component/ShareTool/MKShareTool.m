//
//  MKShareTool.m
//  AiArts
//
//  Created by shenjie on 2020/9/3.
//  Copyright © 2020 沈旭. All rights reserved.
//

#import "MKShareTool.h"

@implementation MKShareTool
SYNTHESIZE_ARC_SINGLETON_FOR_CLASS(MKShareTool)

+ (void)sharePlatformType:(MKShareModel *)shareModel{
    //创建分享消息对象
    UMSocialMessageObject *messageObject = [UMSocialMessageObject messageObject];
    //创建网页内容对象
    if (shareModel.shareType == shareWeb) {
        UMShareWebpageObject *shareObject = [UMShareWebpageObject shareObjectWithTitle:shareModel.title descr:shareModel.des thumImage:[UIImage imageNamed:shareModel.icon]];
        //设置网页地址
        shareObject.webpageUrl =shareModel.shareWebUrl;
        messageObject.shareObject = shareObject;
    }else if (shareModel.shareType == shareImg){
        //创建图片内容对象
        UMShareImageObject *shareObject = [[UMShareImageObject alloc] init];
        //如果有缩略图，则设置缩略图
        shareObject.thumbImage = shareModel.icon;
        [shareObject setShareImage:shareModel.shareImage];
        //分享消息对象设置分享内容对象
        messageObject.shareObject = shareObject;
    }
    //调用分享接口
    [[UMSocialManager defaultManager] shareToPlatform:shareModel.platformType messageObject:messageObject currentViewController:[Utils getCurrentVC] completion:^(id data, NSError *error) {
        if (error) {
            NSLog(@"************Share fail with error %@*********",error);
        }else{
            NSLog(@"response data is %@",data);
        }
    }];
}

- (void)savePhotoLocal :(UIImage *)img{
    UIImageWriteToSavedPhotosAlbum(img, self, @selector(image:didFinishSavingWithError:contextInfo:), nil);
}

- (void)image:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
    NSString *msg = nil ;
    if(error){
        msg = @"保存图片失败" ;
    }else{
        msg = @"保存图片成功" ;
    }
    [HUD toast:msg];
}

@end
