package AppArchive;
use strict;
use warnings;
use JSON::PP;
use Exporter 'import';
our @EXPORT_OK = qw(open_asar select_language_archive);

sub open_asar {
 my($path,$mode)=@_;$mode//= 'read';
 my $open_mode=$mode eq 'write' ? '+<:raw' : '<:raw';
 open my $fh,$open_mode,$path or die "无法打开 ASAR：$path：$!\n";
 read($fh,my $head,16)==16 or die "ASAR 文件头不完整：$path\n";
 my @n=unpack('V4',$head);
 die "ASAR 头格式或索引尺寸异常：$path\n" unless $n[0]==4 && $n[1]>=8 && $n[3]>0 && $n[3]<=100_000_000 && $n[3]<=$n[1]-8;
 read($fh,my $header,$n[3])==$n[3] or die "ASAR 索引不完整：$path\n";
 my $index=eval { decode_json($header) };
 die "ASAR 索引无法解析：$path\n" if $@ || ref($index) ne 'HASH' || ref($index->{files}) ne 'HASH';
 return {path=>$path,fh=>$fh,head=>$head,header=>$header,index=>$index,base=>8+$n[1],header_size=>$n[3]};
}

sub select_language_archive {
 my($app)=@_;
 my $resources="$app/Contents/Resources";
 my @matches;
 for my $name ('app.asar','webview.asar') {
  my $path="$resources/$name";next unless -f $path;
  my $archive=open_asar($path,'read');
  my $assets=$archive->{index}{files}{webview}{files}{assets};
  push @matches,$name if ref($assets) eq 'HASH' && ref($assets->{files}) eq 'HASH';
  close $archive->{fh};
 }
 die "未找到包含 webview/assets 的应用 ASAR。\n" unless @matches;
 die "多个 ASAR 同时包含界面资源，无法安全选择。\n" unless @matches==1;
 return $matches[0];
}
1;
