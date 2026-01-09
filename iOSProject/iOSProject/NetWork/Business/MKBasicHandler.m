//
//  MKBasicHandler.m
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "MKBasicHandler.h"
#import "ResponseModel.h"
#import <YYKit/YYKit.h>

#define  NetErrorMessage @"请检查您的网络!"

@interface MKBasicHandler ()

@end

@implementation MKBasicHandler
SYNTHESIZE_ARC_SINGLETON_FOR_CLASS(MKBasicHandler)

#pragma mark - Public
- (void)sendRequest:(NSString * _Nonnull)method
           postBody:(NSDictionary * _Nullable)postBody
    responseDataCls:(Class _Nullable)responseDataCls
         completion:(RequestCompletion _Nullable)completion {
    NSDictionary *headers = nil;
    headers =[Utils getRequestHeader];
    [[MKRequestManager sharedInstance] ManagePOST:method
                                       parameters:postBody
                                          headers:headers
                                         progress:nil
                                          success:^(NSURLSessionDataTask * _Nullable task, id  _Nullable responseObject) {
        ResponseModel *baseModel = [ResponseModel modelWithJSON:responseObject];
        if(baseModel.code == 200) {
            id dataModel = baseModel.data;
            if (responseDataCls!=NULL) {
                dataModel = [responseDataCls modelWithJSON:baseModel.data];
            }
            if (completion) {
                completion(dataModel?:baseModel.data, nil, baseModel.code);
            }
        }else {
            if(completion) {
                completion(nil, baseModel.message?:NetErrorMessage, baseModel.code);
            }
            if (baseModel.code == AuthFailCode) {
                NSLog(@"鉴权失败");
            }
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nullable error) {
        if (completion) {
            completion(nil, NetErrorMessage, error.code);
        }
    }];
}


@end
