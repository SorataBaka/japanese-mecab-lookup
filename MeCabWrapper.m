#import "MeCabWrapper.h"
#include "mecab.h" // Include the C++ header
#include <string>
#include <vector>

@implementation MeCabWrapper {
    MeCab::Tagger *_tagger;
}

- (instancetype)initWithDictionaryPath:(NSString *)path {
    self = [super init];
    if (self) {
        // Construct the argument string: "-d /path/to/ipadic"
        std::string command = "-d " + std::string([path UTF8String]);
        
        // Create the tagger
        _tagger = MeCab::createTagger(command.c_str());
        
        if (_tagger == NULL) {
            NSLog(@"❌ Failed to initialize MeCab");
            return nil;
        }
    }
    return self;
}

- (NSArray<NSString *> *)tokenize:(NSString *)text {
    if (!_tagger) return @[];
    
    NSMutableArray *results = [NSMutableArray array];
    
    // Parse the text
    const char *input = [text UTF8String];
    const MeCab::Node *node = _tagger->parseToNode(input);
    
    // Iterate over the nodes (morphemes)
    for (; node; node = node->next) {
        // Skip Start/End nodes which are empty
        if (node->stat == MECAB_BOS_NODE || node->stat == MECAB_EOS_NODE) continue;
        
        // Extract the Surface (the word itself)
        std::string word(node->surface, node->length);
        
        // Extract the Feature (the CSV: POS, reading, base form, etc.)
        std::string feature = node->feature;
        
        // For now, let's just combine them "Word | Feature"
        NSString *entry = [NSString stringWithFormat:@"%s | %s", word.c_str(), feature.c_str()];
        [results addObject:entry];
    }
    
    return results;
}

- (void)dealloc {
    if (_tagger) delete _tagger;
}

@end
