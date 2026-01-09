//
//  KeyChainStore.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "KeyChainStore.h"
#import "ValidObjc.h"
@class KeyChainStore;

static NSString *KEY_USERNAME_PASSWORD = @"com.Pnlyy.AIPractice.peilian";

static NSString *KEY_SensorsAnonymousId_PASSWORD = @"com.Pnlyy.AIPractice.peilian.SensorsAnonymousId";

@implementation NSString (UUID)

+ (NSString *)getUUID {
    NSString * strUUID = (NSString *)[KeyChainStore load:KEY_USERNAME_PASSWORD];
    //首次执行该方法时，uuid为空
    if ([strUUID isEqualToString:@""] || !strUUID)
    {
        //获取UUID
        strUUID = [UIDevice currentDevice].identifierForVendor.UUIDString;
        //将该uuid保存到keychain
        [KeyChainStore save:KEY_USERNAME_PASSWORD data:strUUID];
    }
    return strUUID;
}

+ (NSString *)getDeviceAnonymousId {
    NSString *anonymousId = (NSString *)[KeyChainStore load:KEY_SensorsAnonymousId_PASSWORD];
    //首次执行该方法时，uuid为空
    if ([anonymousId isEqualToString:@""] || !anonymousId) {
        Class SAIdentifier = NSClassFromString(@"SAIdentifier");
        SEL uniqueHardwareId = NSSelectorFromString(@"uniqueHardwareId");
        if ([SAIdentifier respondsToSelector:uniqueHardwareId]) {
            anonymousId = ((NSString * (*)(id, SEL))[SAIdentifier methodForSelector:uniqueHardwareId])(SAIdentifier, uniqueHardwareId);
        }
        [KeyChainStore save:KEY_SensorsAnonymousId_PASSWORD data:SafeString(anonymousId)];
    }
    return anonymousId;
}

@end

@implementation KeyChainStore

+ (NSMutableDictionary *)getKeychainQuery:(NSString *)service
{
    return [NSMutableDictionary dictionaryWithObjectsAndKeys:
            (id)kSecClassGenericPassword,(id)kSecClass,
            service, (id)kSecAttrService,
            service, (id)kSecAttrAccount,
            (id)kSecAttrAccessibleAfterFirstUnlock,(id)kSecAttrAccessible,
            nil];
}

// 将UUID保存到钥匙串
+ (void)save:(NSString *)service data:(id)data
{
    //Get search dictionary
    NSMutableDictionary *keychainQuery = [self getKeychainQuery:service];
    //Delete old item before add new item
    SecItemDelete((CFDictionaryRef)keychainQuery);
    //Add new object to search dictionary(Attention:the data format)
    [keychainQuery setObject:[NSKeyedArchiver archivedDataWithRootObject:data] forKey:(id)kSecValueData];
    //Add item to keychain with the search dictionary
    SecItemAdd((CFDictionaryRef)keychainQuery, NULL);
}

// 读取保存到钥匙串的UUID
+ (id)load:(NSString *)service
{
    id ret = nil;
    NSMutableDictionary *keychainQuery = [self getKeychainQuery:service];
    
    [keychainQuery setObject:(id)kCFBooleanTrue forKey:(id)kSecReturnData];
    [keychainQuery setObject:(id)kSecMatchLimitOne forKey:(id)kSecMatchLimit];
    CFDataRef keyData = NULL;
    if (SecItemCopyMatching((CFDictionaryRef)keychainQuery, (CFTypeRef *)&keyData) == noErr)
    {
        @try{
            ret = [NSKeyedUnarchiver unarchiveObjectWithData:(__bridge NSData *)keyData];
        } @catch (NSException *e) {
            NSLog(@"Unarchive of %@ failed: %@", service, e);
        } @finally {
        }
    }
    if (keyData)
        CFRelease(keyData);
    return ret;
}

// 删除保存到钥匙串的UUID
+ (void)deleteKeyData:(NSString *)service
{
    NSMutableDictionary *keychainQuery = [self getKeychainQuery:service];
    SecItemDelete((CFDictionaryRef)keychainQuery);
}

@end
