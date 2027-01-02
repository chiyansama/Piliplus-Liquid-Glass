Pod::Spec.new do |s|
  s.name             = 'pili_clash'
  s.version          = '1.0.0'
  s.summary          = 'Embedded mihomo outbound proxy for PiliPlus.'
  s.homepage         = 'https://github.com/chiyansama/Piliplus-Liquid-Glass'
  s.license          = { :type => 'GPL-3.0' }
  s.author           = 'PiliPlus'
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.public_header_files = 'Classes/**/*.h'
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'
  s.static_framework = true

  unless File.exist?(File.join(__dir__, 'PiliClashCore.xcframework'))
    raise '缺少 PiliClashCore.xcframework，请先运行 bash third_party/pili_clash/build.sh'
  end
  s.vendored_frameworks = 'PiliClashCore.xcframework'
  s.libraries        = 'resolv'
  s.frameworks       = 'Security', 'CoreFoundation'
end
