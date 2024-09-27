# Issue

This example application runs a simple test to demonstrate that on a physical iOS 18 device there is an indeterminate amount of time before the effects of `AVAudioSession setPreferredIOBufferDuration:error:` propagate and become observable on `AVAudioSession.IOBufferDuration`.

The `AVAudioSession` docs state that the `IOBufferDuration` property should be used to determine what the resulting buffer size is after a calling `setPreferredIOBufferDuration:error:`. This presents a problem in that we have no way of determining whether `IOBufferDuration` now reflects the updated state.

There is no callback signalling that the `IOBufferDuration` value is now valid, and this test shows that on a physical iOS 18 device there is no synchronous relationship between the calls to 
* `AVAudioSession setActive:`
* `AVAudioSession setPreferredIOBufferDuration:error:`
* `AVAudioSession.IOBufferDuration`.

Prior to iOS 18 we could rely on a synchronous relationship between these methods. Even now a simulator will always pass this test, but a physical device will almost always fail it.
