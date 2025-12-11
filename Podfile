
platform :ios, '13.0' 
target 'IKara' do
  use_frameworks!
  pod 'Alamofire', '~> 5.9'
  pod 'SwiftLint', '~> 0.58.0'
  pod 'Firebase/Auth'
  pod 'Firebase/Core'
  pod 'GoogleSignIn'
  pod 'FBSDKCoreKit'
  pod 'FBSDKLoginKit'
  pod 'RealmSwift', '~> 10.0'
  pod 'Firebase/Database'
  pod 'Firebase/Functions'
  pod 'Firebase/Analytics'
  pod 'Firebase/Crashlytics'
  pod 'Kingfisher', '~> 7.0'
  pod 'AudioKit', :git => 'https://tools.ikara.co:9443/scm/ios/audiokit.git', :tag => '6.0.1'
  #comment lại để preview
  pod 'CAudioKitEX', :git => 'https://tools.ikara.co:9443/scm/ios/audiokitex.git', :tag => '5.8.8'
  pod 'AudioKitEX', :git => 'https://tools.ikara.co:9443/scm/ios/audiokitex.git', :tag => '5.8.8'
  pod 'KissFFT', :git => 'https://tools.ikara.co:9443/scm/ios/kissfft.git'

  pod 'Soundpipe', :git => 'https://tools.ikara.co:9443/scm/ios/soundpipeaudiokit.git', :tag => '7.2.5'
  pod 'CSoundpipeAudioKit', :git => 'https://tools.ikara.co:9443/scm/ios/soundpipeaudiokit.git', :tag => '7.2.5'
  pod 'SoundpipeAudioKit', :git => 'https://tools.ikara.co:9443/scm/ios/soundpipeaudiokit.git', :tag => '7.2.5'
  #comment lại để preview
  pod 'ReachabilitySwift'
end


post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['CLANG_CXX_LANGUAGE_STANDARD'] = 'gnu++20'
      config.build_settings['CLANG_CXX_LIBRARY'] = 'libc++'
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '13.0'
    end
  end
end
