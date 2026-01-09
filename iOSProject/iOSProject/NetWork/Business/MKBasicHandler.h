//
//  MKBasicHandler.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import <Foundation/Foundation.h>
#import "MKRequestManager.h"

#define AuthFailCode    1002

@interface MKBasicHandler : NSObject
NS_ASSUME_NONNULL_BEGIN
SYNTHESIZE_ARC_SINGLETON_FOR_CLASS_HEADER(MKBasicHandler)

typedef void(^RequestCompletion) (id _Nullable responseObject, NSString * _Nullable errorMeaasge,NSInteger code);

- (void)sendRequest:(NSString * _Nonnull)method
           postBody:(NSDictionary * _Nullable)postBody
    responseDataCls:(Class _Nullable)responseDataCls
         completion:(RequestCompletion _Nullable)completion;
NS_ASSUME_NONNULL_END
@end
