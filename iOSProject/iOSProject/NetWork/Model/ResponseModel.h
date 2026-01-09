//
//  ResponseModel.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import <Foundation/Foundation.h>

@interface ResponseModel : NSObject

@property (nonatomic, assign) NSInteger      code;
@property (nonatomic,   copy) NSString     * message;
@property (nonatomic,   copy) NSDictionary * data;

@end
