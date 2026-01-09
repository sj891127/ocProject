//
//  AiArtsNetworkConfig.h
//  AiArts
//
//  Created by 沈旭 on 2020/8/18.
//  Copyright © 2020 沈旭. All rights reserved.
//

#ifndef AiArtsNetworkConfig_h
#define AiArtsNetworkConfig_h

#pragma mark - Domain
#pragma mark _________Scheme__________
#define SchemeHttp      @"http"
#define SchemeHttps     @"https"

#pragma mark __________Host__________  http://192.168.44.196:18081/art-api/v1/courseUser/courseUserInfo
#define Domain_Dev      @"app-api-qa.peilian.com"
#define Domain_Online   @"app-api-qa.peilian.com"

#pragma mark __________Other________
#define Application     @"app-api"
#define APIVersion      @"v6"

typedef void(^BussinessCallback)(BOOL success, id result, NSString *errMsg);

#pragma mark - Message


#pragma mark - Method
#pragma mark __________Main__________
//首页
static NSString * main_info = @"message/msgSwitchStatus";


#pragma mark - Code
#define CodeSuccess     200

#endif /* AiArtsNetworkConfig_h */
