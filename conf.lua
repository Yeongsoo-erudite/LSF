function love.conf(t)
  t.identity='last_beacon' t.version=love._version t.console=false
  t.window.title='마지막 봉화' t.window.icon='assets/icon.png'
  t.window.width,t.window.height=1180,760
  t.window.minwidth,t.window.minheight=340,560
  t.window.resizable=true t.window.highdpi=true t.window.usedpiscale=false
  t.modules.physics=false t.modules.joystick=false t.modules.video=false
end
