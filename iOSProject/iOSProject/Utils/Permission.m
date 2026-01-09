//
//  AiPermission.m
//  AiArts
//
//  Created by oucaizi on 2020/9/27.
//  Copyright © 2020 沈旭. All rights reserved.
//

#import "Permission.h"

@implementation Permission

+ (void)authPermissionWithType:(PermissionType)type authorized:(void(^)(BOOL grant))grantBlock{
    switch (type) {
        case PermissionTypeCamera:
        {
            AVAuthorizationStatus authStatus = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
            if (authStatus == AVAuthorizationStatusRestricted || authStatus == AVAuthorizationStatusDenied) {
                if (grantBlock) {
                    grantBlock(NO);
                }
                UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"开启相机权限"
                                                                                         message:@"请在手机的设置-隐私-相机权限中允许访问相机"
                                                                                  preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
                    [alertController dismissViewControllerAnimated:YES completion:nil];
                }];
                UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                    NSURL *url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
                    if (@available(ios 10.0, *)) {
                        if ([[UIApplication sharedApplication] canOpenURL:url]) {
                            [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
                        }
                    } else {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
                        if ([[UIApplication sharedApplication] canOpenURL:url]) {
                            [[UIApplication sharedApplication] openURL:url];
                        }
#pragma clang diagnostic pop
                    }
                }];
                [alertController addAction:cancelAction];
                [alertController addAction:okAction];
                [[Utils getCurrentVC] presentViewController:alertController animated:YES completion:nil];
            }else if (authStatus == AVAuthorizationStatusNotDetermined) { //首次打开时，让系统去弹窗
                [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
                    if (granted) {
                        if (grantBlock) {
                            grantBlock(YES);
                        }
                    }else{
                        if (grantBlock) {
                            grantBlock(NO);
                        }
                    }
                }];
            }else if (authStatus == AVAuthorizationStatusAuthorized) {
                if (grantBlock) {
                    grantBlock(YES);
                }
            }
        }
            break;
        case PermissionTypePhoto:{
            PHAuthorizationStatus phStatus = [PHPhotoLibrary authorizationStatus];
            if (phStatus == PHAuthorizationStatusDenied || phStatus == PHAuthorizationStatusRestricted) {
                if (grantBlock) {
                    grantBlock(NO);
                }
                UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"无法使用照片"
                                                                                         message:@"请在iPhone的""设置-隐私-照片""中允许访问照片"
                                                                                  preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
                    [alertController dismissViewControllerAnimated:YES completion:nil];
                }];
                UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                    NSURL *url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
                    if (@available(ios 10.0, *)) {
                        if ([[UIApplication sharedApplication] canOpenURL:url]) {
                            [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
                        }
                    } else {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
                        if ([[UIApplication sharedApplication] canOpenURL:url]) {
                            [[UIApplication sharedApplication] openURL:url];
                        }
#pragma clang diagnostic pop
                    }
                }];
                [alertController addAction:cancelAction];
                [alertController addAction:okAction];
                [[Utils getCurrentVC] presentViewController:alertController animated:YES completion:nil];
            }else if (phStatus == PHAuthorizationStatusNotDetermined){
                //首次打开时，让系统去弹窗
                [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
                    if(status == PHAuthorizationStatusAuthorized) {
                        if (grantBlock) {
                            grantBlock(YES);
                        }
                    }else{
                        if (grantBlock) {
                            grantBlock(NO);
                        }
                    }
                }];
            }else{
                if (grantBlock) {
                    grantBlock(YES);
                }
            }
        }
            break;
        default:
            break;
    }
}

@end
