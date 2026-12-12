Pod::Spec.new do |s|
  s.name             = 'adaptive_video_player_cast'
  s.version          = '0.1.0'
  s.summary          = 'Opens the AirPlay sheet for adaptive_video_player.'
  s.description      = 'The AirPlay route picker used by adaptive_video_player_cast.'
  s.homepage         = 'https://github.com/ahmedalam782/adaptiveVideoPlayer'
  s.license          = { :type => 'MIT' }
  s.author           = { 'adaptive_video_player' => 'noreply@example.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '16.0'
  s.swift_version    = '5.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
end
