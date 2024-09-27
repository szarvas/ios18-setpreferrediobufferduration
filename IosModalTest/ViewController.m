#import "ViewController.h"

#import <AVFoundation/AVFoundation.h>

bool isRoughlyEqual(double a, double b)
{
    return fabs (a - b) < 0.001;
}

@interface ViewController () {
    bool onceFlag;
    NSDate* testStart;
    bool pass;
    double previouslyRequestedBufferSize;
    bool previousBufferSizeRequestRejected;
}

@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *activityIndicator;
@property (weak, nonatomic) IBOutlet UILabel *resultLabel;
@property (weak, nonatomic) IBOutlet UILabel *statusLabel;
@property (strong, nonatomic) NSTimer *timer;

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    onceFlag = false;
    testStart = [NSDate date];
    previouslyRequestedBufferSize = 0.0;
    pass = true;
    previousBufferSizeRequestRejected = false;
    
    [self.activityIndicator startAnimating];
    
    self.resultLabel.hidden = YES;
    self.timer = [NSTimer scheduledTimerWithTimeInterval:0.2
                                                  target:self
                                                selector:@selector(timerCallback)
                                                userInfo:nil
                                                 repeats:YES];
}

- (void)timerCallback {
    NSTimeInterval interval = [[NSDate date] timeIntervalSinceDate:self->testStart];
    
    [self testBufferSizeChange];
    
    if (interval > 5.0 || pass == false)
    {
        [self.timer invalidate];
        self.timer = nil;
        
        [self.activityIndicator stopAnimating];
        self.activityIndicator.hidden = YES;
        
        self.statusLabel.text = @"Test finished";
        self.resultLabel.text = self->pass ? @"PASS" : @"FAIL";
        self.resultLabel.backgroundColor = self->pass ? [UIColor greenColor] : [UIColor redColor];
        self.resultLabel.hidden = NO;
    }
}

- (void)testBufferSizeChange {
    NSError* error = nil;
    
    if (! onceFlag)
    {
        onceFlag = true;
                
        NSUInteger options = 0;
        options |= AVAudioSessionCategoryOptionDefaultToSpeaker
        | AVAudioSessionCategoryOptionAllowBluetooth
        | AVAudioSessionCategoryOptionAllowAirPlay
        | AVAudioSessionCategoryOptionAllowBluetoothA2DP;
        
        [[AVAudioSession sharedInstance] setCategory: AVAudioSessionCategoryPlayAndRecord
                                         withOptions: options
                                               error: &error];
        
        if (error != nil)
            NSLog(@"%@", error.localizedDescription);
    }
    
    AVAudioSession* session = [AVAudioSession sharedInstance];
    [session setActive:FALSE error:&error];
    
    if (error != nil)
        NSLog(@"%@", error.localizedDescription);
    
    [session setActive:TRUE error:&error];
    
    if (error != nil)
        NSLog(@"%@", error.localizedDescription);
    
    double currentBufferSize = session.IOBufferDuration;
    
    double currentlyRequestedBufferSize = currentBufferSize < 0.02 ? currentBufferSize * 2.0 : currentBufferSize / 2.0;
    
    [session setPreferredIOBufferDuration: currentlyRequestedBufferSize error: &error];
    
    if (error != nil)
        NSLog(@"%@", error.localizedDescription);
    
    double bufferSizeAfterRequest = session.IOBufferDuration;
    
    //==========================================================================
    if (previousBufferSizeRequestRejected && isRoughlyEqual(previouslyRequestedBufferSize, currentBufferSize))
    {
        pass = false;
    }
    
    //==========================================================================
    previouslyRequestedBufferSize = currentlyRequestedBufferSize;
    
    if (! isRoughlyEqual(currentlyRequestedBufferSize, bufferSizeAfterRequest))
        previousBufferSizeRequestRejected = true;
    else
        previousBufferSizeRequestRejected = false;
}

@end
