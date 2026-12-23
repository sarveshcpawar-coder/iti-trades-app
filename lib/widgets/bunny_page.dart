import '../models/video_manifest.dart';

/// Lets the video screen jump the Bunny player to a moment, and close its
/// full screen.
class BunnyController {
  void Function(int seconds, bool play)? _seek;
  void attach(void Function(int seconds, bool play) seek) => _seek = seek;

  /// Jumps to [seconds] and starts playing. With [play] false a paused video
  /// stays paused.
  void seek(int seconds, {bool play = true}) => _seek?.call(seconds, play);

  /// Closes the player's own full screen, if it is open.
  void Function()? leaveFullscreen;
}

/// A small page holding the Bunny embed. It reports the playing second and
/// the video's length (through the KPlayer channel on phones, to the parent page on the web)
/// and jumps on seek(s,play), using Bunny's player.js messages.
String bunnyPage(String videoId, int start) {
  final src =
      'https://iframe.mediadelivery.net/embed/$bunnyLibrary/'
      '${Uri.encodeComponent(videoId)}'
      '?autoplay=false&preload=true&responsive=true${start > 0 ? '&t=$start' : ''}';
  return '''<!DOCTYPE html><html><head>
<meta name="viewport" content="width=device-width,initial-scale=1">
<style>html,body{margin:0;height:100%;background:#000;overflow:hidden}
iframe{border:0;width:100%;height:100%}</style></head><body>
<iframe id="v" src="$src" allow="accelerometer;gyroscope;autoplay;encrypted-media;picture-in-picture;fullscreen" allowfullscreen></iframe>
<script>
var f=document.getElementById('v'),start=$start;
function send(m,v){f.contentWindow.postMessage(JSON.stringify({context:'player.js',version:'0.0.11',method:m,value:v}),'*');}
function out(s,d){try{if(window.KPlayer){KPlayer.postMessage(s+'/'+d);}else{parent.postMessage({kaushalyaPos:s,kaushalyaDur:d},'*');}}catch(e){}}
function seek(s,p){send('setCurrentTime',s);if(p)send('play');}
window.addEventListener('message',function(e){
 var d=e.data;
 if(d&&d.kaushalyaSeek!==undefined){seek(d.kaushalyaSeek,d.kaushalyaPlay);return;}
 if(typeof d==='string'){try{d=JSON.parse(d);}catch(x){return;}}
 if(!d||d.context!=='player.js')return;
 if(d.event==='ready'){send('addEventListener','timeupdate');if(start>0)send('setCurrentTime',start);}
 else if(d.event==='timeupdate'&&d.value){out(Math.floor(d.value.seconds),Math.floor(d.value.duration||0));}
});
</script></body></html>''';
}
