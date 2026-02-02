#import <Foundation/Foundation.h>

@interface MeCabToken : NSObject
@property (nonatomic, strong) NSString *surface;
@property (nonatomic, strong) NSString *reading;
@property (nonatomic, strong) NSString *baseForm;
@property (nonatomic, strong) NSString *partOfSpeech;
@end

@interface MeCabWrapper : NSObject

- (instancetype)initWithDictionaryPath:(NSString *)path;
- (NSArray<MeCabToken *> *)tokenize:(NSString *)text;

@end
