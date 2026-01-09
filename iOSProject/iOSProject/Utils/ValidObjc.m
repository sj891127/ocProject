//
//  ValidObjc.m
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "ValidObjc.h"

@implementation ValidObjc

NSString* SafeString(id a) {
    return [ValidObjc safeStr:a];
}

BOOL ValidString(id a) {
    return [ValidObjc validString:a];
}

+ (NSString*)safeStr:(id)obj {
    if ([ValidObjc validString:obj]) {
        return (NSString*)obj;
    } else {
        return @"";
    }
}

+ (BOOL)isEmpty:(id)objc {
    if ([objc isKindOfClass:[NSString class]]) {
        NSString* str = (NSString*)objc;
        if (str.length == 0) {
            return YES;
        }
    }
    if ([objc isKindOfClass:[NSArray class]]) {
        NSArray* array = (NSArray*)objc;
        if (array.count == 0) {
            return YES;
        }
    }
    if ([objc isKindOfClass:[NSDictionary class]]) {
        NSDictionary* dic = (NSDictionary*)objc;
        if (dic.count == 0) {
            return YES;
        }
    }
    return NO;
}


+ (BOOL)isNull:(id)objc {
    if (nil==objc || [objc isEqual:[NSNull null]] || [objc isEqual:@"<null>"] || [objc isEqual:@"null"] || [objc isEqual:@"(null)"] ||  objc==Nil || objc==NULL || [objc isEqual:@"<nil>"] || [objc isEqual:@"nil"]) {
        return YES;
    }else{
        return NO;
    }
}

+ (BOOL)isFullSpace:(NSString *)str {
    if(!str) {
        return YES;
    }else {
        NSCharacterSet *set = [NSCharacterSet whitespaceAndNewlineCharacterSet];
        NSString *trimedString = [str stringByTrimmingCharactersInSet:set];
        if([trimedString length] == 0) {
            return YES;
        }else {
            return NO;
        }
    }
}

+ (BOOL)validString:(id)obj {
    if ([ValidObjc isNull:obj]) {
        return NO;
    }
    if (![obj isKindOfClass:[NSString class]]) {
        return NO;
    }
    
    NSString *str = (NSString*)obj;
    if (str.length>0 && ![ValidObjc isFullSpace:str]) {
        return YES;
    } else {
        return NO;
    }
}


+ (BOOL)validArray:(id)obj {
    if ([ValidObjc isNull:obj]) {
        return NO;
    }
    if (![obj isKindOfClass:[NSArray class]]) {
        return NO;
    }
    NSArray *array = (NSArray*)obj;
    if (array.count>0) {
        return YES;
    }
    return NO;
}

+ (BOOL)validDictionary:(id)obj {
    if ([ValidObjc isNull:obj]) {
        return NO;
    }
    if (![obj isKindOfClass:[NSDictionary class]]) {
        return NO;
    }
    NSDictionary *dict = (NSDictionary*)obj;
    if (dict.allKeys.count>0) {
        return YES;
    }
    return NO;
}

+ (BOOL)validObject:(id)obj {
    if ([ValidObjc isNull:obj]) {
        return NO;
    }
    if ([ValidObjc isEmpty:obj]) {
        return NO;
    }
    if ([obj isKindOfClass:[NSString class]] && [ValidObjc isFullSpace:(NSString*)obj]) {
        return NO;
    }
    return YES;
}

@end
