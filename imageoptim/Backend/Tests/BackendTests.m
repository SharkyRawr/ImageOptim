//
//  BackendTests.m
//  BackendTests
//
//  Created by Kornel on 20/04/2015.
//
//

@import Cocoa;
#import <XCTest/XCTest.h>
#import "Job.h"
#import "JobQueue.h"
#import "File.h"

@interface BackendTests : XCTestCase

@end

@implementation BackendTests

- (void)setUp {
    [super setUp];
    // Put setup code here. This method is called before the invocation of each test method in the class.
}

- (void)tearDown {
    // Put teardown code here. This method is called after the invocation of each test method in the class.
    [super tearDown];
}

- (void)testCompressOne {
    NSURL *origPath = [[NSBundle bundleForClass:[self class]] URLForResource:@"unoptimized" withExtension:@"png"];
    NSURL *path = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:[[NSUUID UUID] UUIDString]]];

    NSFileManager *fm = [NSFileManager defaultManager];
    XCTAssertTrue([fm copyItemAtURL:origPath toURL:path error:nil]);

    Job *f = [[Job alloc] initWithFilePath:path resultsDatabase:nil];
    JobQueue *q = [[JobQueue alloc] initWithCPUs:4
                                            dirs:1
                                           files:4
                                        defaults:[NSUserDefaults standardUserDefaults]];

    [q addJob:f];
    XCTAssertTrue([f isBusy]);
    XCTAssertFalse([f isDone]);
    XCTAssertFalse([f isFailed]);
    [q wait];
    XCTAssertFalse([f isBusy]);

    NSNumber *size, *origSize;
    [path removeAllCachedResourceValues];
    [origPath removeAllCachedResourceValues];

    XCTAssertTrue([path getResourceValue:&size forKey:NSURLFileSizeKey error:nil]);
    XCTAssertTrue([origPath getResourceValue:&origSize forKey:NSURLFileSizeKey error:nil]);

    XCTAssertTrue([f isDone]);
    XCTAssertFalse([f isFailed]);
    XCTAssertFalse([f isStoppable]);

    XCTAssertLessThan(1, 2);
    XCTAssertLessThan([size integerValue], [origSize integerValue]);
    XCTAssertLessThanOrEqual(1, 2);
    // Require at least two-thirds savings across optimizer versions.
    XCTAssertLessThanOrEqual([size integerValue], [origSize integerValue] / 3);

    XCTAssertTrue([f canRevert]);

    XCTAssertEqual([[f byteSizeOptimized] integerValue], [size integerValue]);
    XCTAssertEqual([[f byteSizeOriginal] integerValue], [origSize integerValue]);
}

- (void)testPngquantWithFullPalette {
    NSBundle *backend = [NSBundle bundleForClass:[Job class]];
    NSURL *pngquant = [backend URLForAuxiliaryExecutable:@"pngquant"] ?:
        [backend URLForResource:@"pngquant" withExtension:@""];
    NSURL *fixture = [[NSBundle bundleForClass:[self class]] URLForResource:@"unoptimized" withExtension:@"png"];
    NSFileHandle *input = fixture ? [NSFileHandle fileHandleForReadingFromURL:fixture error:nil] : nil;
    XCTAssertNotNil(pngquant);
    XCTAssertNotNil(input);
    if (!pngquant || !input) return;

    NSPipe *output = [NSPipe pipe];
    NSTask *task = [[NSTask alloc] init];
    task.executableURL = pngquant;
    task.arguments = @[@"256", @"--skip-if-larger", @"-s3", @"--quality", @"80-100", @"-"];
    task.standardInput = input;
    task.standardOutput = output;
    NSError *error = nil;
    if (![task launchAndReturnError:&error]) {
        XCTFail(@"pngquant did not launch: %@", error);
        return;
    }

    NSData *image = [output.fileHandleForReading readDataToEndOfFile];
    [task waitUntilExit];
    XCTAssertEqual(task.terminationStatus, 0);
    XCTAssertNotNil([NSBitmapImageRep imageRepWithData:image]);
}

- (void)testCompressWebP {
    NSURL *original = [[NSBundle bundleForClass:[self class]] URLForResource:@"unoptimized" withExtension:@"webp"];
    NSURL *path = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.webp", [NSUUID UUID].UUIDString]]];
    XCTAssertTrue([[NSFileManager defaultManager] copyItemAtURL:original toURL:path error:nil]);

    NSData *before = [NSData dataWithContentsOfURL:path];
    XCTAssertEqualObjects([[[File alloc] initWithData:before fromPath:path] mimeType], @"image/webp");

    Job *job = [[Job alloc] initWithFilePath:path resultsDatabase:nil];
    JobQueue *queue = [[JobQueue alloc] initWithCPUs:1 dirs:1 files:1 defaults:NSUserDefaults.standardUserDefaults];
    [queue addJob:job];
    [queue wait];

    XCTAssertTrue(job.isDone);
    XCTAssertFalse(job.isFailed);
    XCTAssertTrue(job.isOptimized);
    NSData *after = [NSData dataWithContentsOfURL:path];
    XCTAssertLessThan(after.length, before.length);
    XCTAssertEqualObjects([[[File alloc] initWithData:after fromPath:path] mimeType], @"image/webp");
}


- (void)testAVIFBrands {
    NSURL *path = [NSURL fileURLWithPath:@"/tmp/image-without-extension"];
    unsigned char header[] = {0, 0, 0, 24, 'f', 't', 'y', 'p', 'm', 'i', 'f', '1',
                              0, 0, 0, 0, 'm', 'i', 'f', '1', 'a', 'v', 'i', 'f'};
    NSData *data = [NSData dataWithBytes:header length:sizeof(header)];
    XCTAssertEqualObjects([[[File alloc] initWithData:data fromPath:path] mimeType], @"image/avif");
    header[23] = 's';
    data = [NSData dataWithBytes:header length:sizeof(header)];
    XCTAssertEqualObjects([[[File alloc] initWithData:data fromPath:path] mimeType], @"image/avif");
    for (NSUInteger length = 0; length < sizeof(header); length++) {
        data = [NSData dataWithBytes:header length:length];
        XCTAssertNil([[[File alloc] initWithData:data fromPath:path] mimeType]);
    }
    header[23] = 'c'; // An unrelated HEIF brand is not AVIF.
    data = [NSData dataWithBytes:header length:sizeof(header)];
    XCTAssertNil([[[File alloc] initWithData:data fromPath:path] mimeType]);
}

- (void)testCompressAVIF {
    NSURL *original = [[NSBundle bundleForClass:self.class] URLForResource:@"unoptimized" withExtension:@"avif"];
    // No extension, matching the Finder extension's temporary input paths.
    NSURL *path = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString]];
    XCTAssertTrue([[NSFileManager defaultManager] copyItemAtURL:original toURL:path error:nil]);
    NSData *before = [NSData dataWithContentsOfURL:path];
    XCTAssertEqualObjects([[[File alloc] initWithData:before fromPath:path] mimeType], @"image/avif");
    Job *job = [[Job alloc] initWithFilePath:path resultsDatabase:nil];
    JobQueue *queue = [[JobQueue alloc] initWithCPUs:1 dirs:1 files:1 defaults:NSUserDefaults.standardUserDefaults];
    [queue addJob:job];
    [queue wait];
    XCTAssertTrue(job.isDone);
    XCTAssertFalse(job.isFailed);
    XCTAssertTrue(job.isOptimized);
    NSData *after = [NSData dataWithContentsOfURL:path];
    XCTAssertLessThan(after.length, before.length);
    XCTAssertEqualObjects([[[File alloc] initWithData:after fromPath:path] mimeType], @"image/avif");
    Job *second = [[Job alloc] initWithFilePath:path resultsDatabase:nil];
    [queue addJob:second];
    [queue wait];
    XCTAssertTrue(second.isDone);
    XCTAssertFalse(second.isFailed);
    XCTAssertEqualObjects(after, [NSData dataWithContentsOfURL:path]);
    XCTAssertTrue([[NSFileManager defaultManager] removeItemAtURL:path error:nil]);
}

- (void)testJXLSignatures {
    NSURL *path = [NSURL fileURLWithPath:@"/tmp/image-without-extension"];
    const unsigned char container[] = {0,0,0,12,'J','X','L',' ',13,10,135,10};
    const unsigned char codestream[] = {255,10,0,0,0,0};
    XCTAssertEqualObjects([[[File alloc] initWithData:[NSData dataWithBytes:container length:sizeof(container)] fromPath:path] mimeType], @"image/jxl");
    XCTAssertEqualObjects([[[File alloc] initWithData:[NSData dataWithBytes:codestream length:sizeof(codestream)] fromPath:path] mimeType], @"image/jxl");
    for (NSUInteger length = 0; length < sizeof(container); length++) {
        XCTAssertNil([[[File alloc] initWithData:[NSData dataWithBytes:container length:length] fromPath:path] mimeType]);
    }
}

- (void)testCompressJXL {
    NSURL *original = [[NSBundle bundleForClass:self.class] URLForResource:@"unoptimized" withExtension:@"jxl"];
    // No extension, matching the Finder extension's temporary input paths.
    NSURL *path = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString]];
    XCTAssertTrue([[NSFileManager defaultManager] copyItemAtURL:original toURL:path error:nil]);
    NSData *before = [NSData dataWithContentsOfURL:path];
    XCTAssertEqualObjects([[[File alloc] initWithData:before fromPath:path] mimeType], @"image/jxl");
    Job *job = [[Job alloc] initWithFilePath:path resultsDatabase:nil];
    JobQueue *queue = [[JobQueue alloc] initWithCPUs:1 dirs:1 files:1 defaults:NSUserDefaults.standardUserDefaults];
    [queue addJob:job];
    [queue wait];
    XCTAssertTrue(job.isDone);
    XCTAssertFalse(job.isFailed);
    XCTAssertTrue(job.isOptimized);
    NSData *after = [NSData dataWithContentsOfURL:path];
    XCTAssertLessThan(after.length, before.length);
    XCTAssertEqualObjects([[[File alloc] initWithData:after fromPath:path] mimeType], @"image/jxl");
    Job *second = [[Job alloc] initWithFilePath:path resultsDatabase:nil];
    [queue addJob:second];
    [queue wait];
    XCTAssertTrue(second.isDone);
    XCTAssertFalse(second.isFailed);
    XCTAssertEqualObjects(after, [NSData dataWithContentsOfURL:path]);
    XCTAssertTrue([[NSFileManager defaultManager] removeItemAtURL:path error:nil]);
}

- (void)testQOIHeader {
    NSURL *path = [NSURL fileURLWithPath:@"/tmp/image-without-extension"];
    unsigned char header[] = {'q', 'o', 'i', 'f', 0, 0, 0, 8, 0, 0, 0, 8, 4, 0,
                              0, 0, 0, 0, 0, 0, 0, 1};
    XCTAssertEqualObjects([[[File alloc] initWithData:[NSData dataWithBytes:header length:sizeof(header)] fromPath:path] mimeType], @"image/qoi");
    for (NSUInteger length = 0; length < sizeof(header); length++) {
        XCTAssertNil([[[File alloc] initWithData:[NSData dataWithBytes:header length:length] fromPath:path] mimeType]);
    }
    header[7] = 0;
    XCTAssertNil([[[File alloc] initWithData:[NSData dataWithBytes:header length:sizeof(header)] fromPath:path] mimeType]);
    header[7] = 8;
    header[11] = 0;
    XCTAssertNil([[[File alloc] initWithData:[NSData dataWithBytes:header length:sizeof(header)] fromPath:path] mimeType]);
    header[11] = 8;
    header[12] = 2;
    XCTAssertNil([[[File alloc] initWithData:[NSData dataWithBytes:header length:sizeof(header)] fromPath:path] mimeType]);
    header[12] = 3;
    header[13] = 1;
    XCTAssertEqualObjects([[[File alloc] initWithData:[NSData dataWithBytes:header length:sizeof(header)] fromPath:path] mimeType], @"image/qoi");
    header[13] = 2;
    XCTAssertNil([[[File alloc] initWithData:[NSData dataWithBytes:header length:sizeof(header)] fromPath:path] mimeType]);
}

- (void)testCompressQOI {
    NSURL *original = [[NSBundle bundleForClass:self.class] URLForResource:@"unoptimized" withExtension:@"qoi"];
    // No extension, matching the Finder extension's temporary input paths.
    NSURL *path = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString]];
    XCTAssertTrue([[NSFileManager defaultManager] copyItemAtURL:original toURL:path error:nil]);
    NSData *before = [NSData dataWithContentsOfURL:path];
    XCTAssertEqualObjects([[[File alloc] initWithData:before fromPath:path] mimeType], @"image/qoi");
    Job *job = [[Job alloc] initWithFilePath:path resultsDatabase:nil];
    JobQueue *queue = [[JobQueue alloc] initWithCPUs:1 dirs:1 files:1 defaults:NSUserDefaults.standardUserDefaults];
    [queue addJob:job];
    [queue wait];
    XCTAssertTrue(job.isDone);
    XCTAssertFalse(job.isFailed);
    XCTAssertTrue(job.isOptimized);
    NSData *after = [NSData dataWithContentsOfURL:path];
    XCTAssertLessThan(after.length, before.length);
    XCTAssertEqualObjects([[[File alloc] initWithData:after fromPath:path] mimeType], @"image/qoi");
    XCTAssertTrue(job.canRevert);
    XCTAssertEqual(job.byteSizeOriginal.unsignedIntegerValue, before.length);
    XCTAssertEqual(job.byteSizeOptimized.unsignedIntegerValue, after.length);
    Job *second = [[Job alloc] initWithFilePath:path resultsDatabase:nil];
    [queue addJob:second];
    [queue wait];
    XCTAssertTrue(second.isDone);
    XCTAssertFalse(second.isFailed);
    XCTAssertEqualObjects(after, [NSData dataWithContentsOfURL:path]);
    XCTAssertTrue([[NSFileManager defaultManager] removeItemAtURL:path error:nil]);
}

- (void)testMalformedQOILeavesOriginalUntouched {
    // Valid header and end marker, but no chunks for the declared 8x8 image.
    const unsigned char bytes[] = {'q', 'o', 'i', 'f', 0, 0, 0, 8, 0, 0, 0, 8, 4, 0,
                                 0, 0, 0, 0, 0, 0, 0, 1};
    NSData *before = [NSData dataWithBytes:bytes length:sizeof(bytes)];
    NSURL *path = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString]];
    XCTAssertTrue([before writeToURL:path atomically:YES]);
    XCTAssertEqualObjects([[[File alloc] initWithData:before fromPath:path] mimeType], @"image/qoi");
    Job *job = [[Job alloc] initWithFilePath:path resultsDatabase:nil];
    JobQueue *queue = [[JobQueue alloc] initWithCPUs:1 dirs:1 files:1 defaults:NSUserDefaults.standardUserDefaults];
    [queue addJob:job];
    [queue wait];
    XCTAssertTrue(job.isDone);
    XCTAssertTrue(job.isFailed);
    XCTAssertFalse(job.isOptimized);
    XCTAssertEqualObjects(before, [NSData dataWithContentsOfURL:path]);
    XCTAssertTrue([[NSFileManager defaultManager] removeItemAtURL:path error:nil]);
}

@end
