Pod::Spec.new do |s|
  s.name         = "SwiftTrigger"
  s.version      = "3.0.0"
  s.summary      = "Fire actions based on how many times an event has run."

  s.description  = <<-DESC
    SwiftTrigger fires an action based on run counts:
    * the first run
    * the Nth run
    * every Nth run
    * every Nth run, for a limited number of cycles

    v3 is dependency-free (no Core Data), Sendable, and supports all Apple platforms.
                   DESC

  s.homepage     = "https://github.com/guoyingtao/Trigger"
  s.license      = { :type => "MIT", :file => "LICENSE" }
  s.author       = { "Yingtao Guo" => "guoyingtao@outlook.com" }

  s.swift_version = "5.9"
  s.ios.deployment_target      = "13.0"
  s.osx.deployment_target      = "10.15"
  s.tvos.deployment_target     = "13.0"
  s.watchos.deployment_target  = "6.0"
  s.visionos.deployment_target = "1.0"

  s.source       = { :git => "https://github.com/guoyingtao/Trigger.git", :tag => "#{s.version}" }
  s.source_files = "Sources/SwiftTrigger/**/*.swift"
  s.resource_bundles = { "SwiftTrigger_Privacy" => ["Sources/SwiftTrigger/Resources/PrivacyInfo.xcprivacy"] }
end
