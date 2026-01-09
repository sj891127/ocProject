//
//  MKIAPDelegateImpl.m
//  iOSMain
//
//  Created by shenjie on 2020/11/25.
//

#import "MKIAPDelegateImpl.h"

@implementation MKIAPDelegateImpl
SYNTHESIZE_ARC_SINGLETON_FOR_CLASS(MKIAPDelegateImpl)
- (instancetype)init {
    if (self = [super init]) {
        
    }
    return self;;
}

#pragma mark - Request
- (void)doIAP:(NSString *)productId {
    SKProductsRequest *productsRequest = [[SKProductsRequest alloc] initWithProductIdentifiers:[NSSet setWithArray:@[productId]]];
    productsRequest.delegate =  self;
    [productsRequest start];
    [HUD showLoading];
    [[SKPaymentQueue defaultQueue] addTransactionObserver:self];
}

#pragma mark __________SKProductsRequestDelegate__________
- (void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response  {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (response.products.count>0) {
            SKProduct *product = response.products.firstObject;
            SKPayment *payment = [SKPayment paymentWithProduct:product];
            //发送内购请求
            [[SKPaymentQueue defaultQueue] addPayment:payment];
        } else {
            [HUD toast:@"找不到可购买的商品"];
        }
    });
}

#pragma mark __________SKRequestDelegate__________
- (void)requestDidFinish:(SKRequest *)request {
    [HUD hiddenLoading];
}
- (void)request:(SKRequest *)request didFailWithError:(NSError *)error {
    [HUD hiddenLoading];
    [HUD toast:error.localizedDescription];
}

#pragma mark - Observer
- (void)paymentQueue: (SKPaymentQueue *)queue updatedTransactions:(NSArray *)transactions {
    NSLog(@"IAP payment observer:%@", @"updatedTransactions");
    for (SKPaymentTransaction * transaction in transactions){
        [self handlePayment:transaction];
    }
}

- (void)paymentQueue:(SKPaymentQueue *)queue removedTransactions:(NSArray<SKPaymentTransaction *> *)transactions {
    NSLog(@"IAP payment observer:%@", @"removedTransactions");
    [[SKPaymentQueue defaultQueue] removeTransactionObserver:self];
}

- (void)paymentQueue:(SKPaymentQueue *)queue restoreCompletedTransactionsFailedWithError:(NSError *)error {
    NSLog(@"IAP payment observer:%@", @"restoreCompletedTransactionsFailedWithError");
}

- (void)paymentQueueRestoreCompletedTransactionsFinished:(SKPaymentQueue *)queue {
    NSLog(@"IAP payment observer:%@", @"paymentQueueRestoreCompletedTransactionsFinished");
}

- (void)paymentQueue:(SKPaymentQueue *)queue updatedDownloads:(NSArray<SKDownload *> *)downloads {
    NSLog(@"IAP payment observer:%@", @"updatedDownloads");
}

- (BOOL)paymentQueue:(SKPaymentQueue *)queue shouldAddStorePayment:(SKPayment *)payment forProduct:(SKProduct *)product {
    NSLog(@"IAP payment observer:%@", @"shouldAddStorePayment");
    return YES;
}

- (void)paymentQueueDidChangeStorefront:(SKPaymentQueue *)queue {
    NSLog(@"IAP payment observer:%@", @"paymentQueueDidChangeStorefront");
}

- (void)paymentQueue:(SKPaymentQueue *)queue didRevokeEntitlementsForProductIdentifiers:(NSArray<NSString *> *)productIdentifiers {
    NSLog(@"IAP payment observer:%@", @"didRevokeEntitlementsForProductIdentifiers");
}

#pragma mark - Private
- (void)handlePayment:(SKPaymentTransaction *)transaction {
    switch(transaction.transactionState) {
        case SKPaymentTransactionStatePurchasing: {
            [HUD hiddenLoading];
        }
            break;
        case SKPaymentTransactionStatePurchased:
        case SKPaymentTransactionStateRestored: {
            [HUD hiddenLoading];
            [HUD toast:@"购买成功"];
            [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
        }
            break;
        case SKPaymentTransactionStateFailed: {
            [HUD hiddenLoading];
            [HUD toast:transaction.error.localizedDescription];
            [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
        }
            break;
        default:
            break;
    }
}

@end
