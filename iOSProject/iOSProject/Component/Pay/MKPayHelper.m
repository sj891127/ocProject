//
//  MKPayHelper.m
//  iOSMain
//
//  Created by shenjie on 2020/11/25.
//

#import "MKPayHelper.h"
#import "MKIAPDelegateImpl.h"
#import <StoreKit/StoreKit.h>

@interface MKPayHelper ()

@end

@implementation MKPayHelper

#pragma mark - IAP
+ (void)startIAP:(NSString *)identifier {
    if ([SKPaymentQueue canMakePayments]) {
        static NSString *productPrefix = @"iap.miaoke";
        NSString *productId = @"";
        productId = [NSString stringWithFormat:@"%@.coreClass", productPrefix];
        [[MKIAPDelegateImpl sharedInstance] doIAP:productId];
    } else {
        [HUD toast:@"请在设备的设置中打开应用内购买开关"];
    }
}

@end
