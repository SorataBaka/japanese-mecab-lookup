#import "MeCabWrapper.h"
#include "mecab.h"

// --- ADD THIS BLOCK ---
@implementation MeCabToken
@end
// ----------------------

@implementation MeCabWrapper {
    mecab_t *mecab;
}

- (instancetype)initWithDictionaryPath:(NSString *)path {
    self = [super init];
    if (self) {
        // CRITICAL FIX:
        // 1. "-d %@" tells MeCab where the dictionary is.
        // 2. "-r /dev/null" prevents MeCab from crashing by looking for a global mecabrc file that doesn't exist in iOS/macOS apps.
        NSString *command = [NSString stringWithFormat:@"-d %@ -r /dev/null", path];
        
        // Initialize the tagger with the command string
        mecab = mecab_new2([command UTF8String]);
        
        if (mecab == NULL) {
            NSLog(@"❌ CRITICAL: mecab_new2 returned NULL. The dictionary binaries might be invalid or the path is malformed.");
            return nil;
        } else {
            NSLog(@"✅ MeCab Tagger initialized successfully!");
        }
    }
    return self;
}

- (NSArray<MeCabToken *> *)tokenize:(NSString *)text {
    if (mecab == NULL || text.length == 0) {
        return @[];
    }
    
    NSMutableArray *tokens = [NSMutableArray array];
    
    // Use a const char pointer for the text
    const char *input = [text cStringUsingEncoding:NSUTF8StringEncoding];
    
    // Generate nodes
    const mecab_node_t *node = mecab_sparse_tonode(mecab, input);
    
    // Check if node is valid
    if (node == NULL) {
        return @[];
    }
    
    // Iterate (Skip the first BOS node)
    for (; node; node = node->next) {
        // Skip BOS (Beginning) and EOS (End) nodes which have stat 2 or 3
        if (node->stat == MECAB_BOS_NODE || node->stat == MECAB_EOS_NODE) {
            continue;
        }
        
        // Convert C strings back to NSString
        NSString *surface = [[NSString alloc] initWithBytes:node->surface
                                                     length:node->length
                                                   encoding:NSUTF8StringEncoding];
        
        NSString *feature = [NSString stringWithUTF8String:node->feature];
        
        // Create your token object
        MeCabToken *token = [[MeCabToken alloc] init];
        token.surface = surface;
        
        // Parse the CSV feature string (pos, reading, etc.)
        // Example feature: "Noun,General,*,*,*,*,Cat,Neko,Neko"
        NSArray *features = [feature componentsSeparatedByString:@","];
        if (features.count > 0) token.partOfSpeech = features[0];
        if (features.count > 7) token.reading = features[7]; // Reading is usually index 7
        if (features.count > 6) token.baseForm = features[6]; // Base form is usually index 6
        
        [tokens addObject:token];
    }
    
    return tokens;
}

- (void)dealloc {
    if (mecab != NULL) {
        mecab_destroy(mecab);
    }
}

@end
