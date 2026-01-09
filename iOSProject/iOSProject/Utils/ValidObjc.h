//
//  ValidObjc.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

#define NOT_NULL(o)      [ValidObjc notNull:(o)]
#define NOT_EMPTY(o)     [ValidObjc notEmpty:(o)]
#define NOT_FULL_SPACE(o) [ValidObjc notFullSpace:(o)]

#define VALID_STRING(a)     [ValidObjc validString:(a)]
#define VALID_ARRAY(a)      [ValidObjc validArray:(a)]
#define VALID_DICTIONARY(a) [ValidObjc validDictionary:(a)]
#define VALID_OBJECT(a)     [ValidObjc validObject:(a)]

@interface ValidObjc : NSObject

BOOL IsNull(id o);
BOOL IsEmpty(id o);
BOOL IsFullSpace(id o);
BOOL ValidString(id a);
NSString* SafeString(id a);

+ (BOOL)validString:(id)obj;
+ (BOOL)validArray:(id)obj;
+ (BOOL)validDictionary:(id)obj;
+ (BOOL)validObject:(id)obj;
@end

NS_ASSUME_NONNULL_END
