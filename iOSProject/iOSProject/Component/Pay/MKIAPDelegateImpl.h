//
//  MKIAPDelegateImpl.h
//  iOSMain
//
//  Created by shenjie on 2020/11/25.
//

#import <Foundation/Foundation.h>
#import <StoreKit/StoreKit.h>

@interface MKIAPDelegateImpl : NSObject <SKProductsRequestDelegate, SKRequestDelegate, SKPaymentTransactionObserver>
SYNTHESIZE_ARC_SINGLETON_FOR_CLASS_HEADER(MKIAPDelegateImpl)

- (void)doIAP:(NSString *)productId;

@end
