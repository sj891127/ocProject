Pod::Spec.new do |s|
  s.name = "CommomKit"
  s.version = "0.0.1"
  s.homepage = 'http://gitlab.pnlyy.com/shenjie/CommomKit'
  s.summary = "A short description of CommomKit."
  s.source           = { :git => 'http://gitlab.pnlyy.com/shenjie/CommomKit', :tag => s.version }
  s.source_files = 'CommomKit', 'CommomKit/**/*.{h,m}'
  s.license = {"type"=>"MIT", "file"=>"LICENSE"}
  s.authors = {"shenjie"=>"466833215@qq.com"}
  s.ios.deployment_target    = '9.0'
  s.requires_arc = true
end
