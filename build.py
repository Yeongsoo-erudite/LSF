import sys
R=lambda f:open('src/'+f).read()
ui=R('ui0.js')+R('art.js')+R('ui.js')
def make(wrap):return R('head.html')+'<style>'+R('style.css')+'</style>'+R('body.html')+'<script id="engine">'+R('engine.js').replace('/*DATA*/',R('data.js'))+'</script>\n\n<script>\n'+('{\n' if wrap else '')+ui+('}\n' if wrap else '')+'</script>\n</body>\n</html>\n'
open('index.html','w').write(make(1));open('t.html','w').write(make(0))
