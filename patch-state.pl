#!/usr/bin/perl
use strict;use warnings;use utf8;use JSON::PP;
use FindBin qw($Bin);use lib $Bin;
use AppArchive qw(open_asar select_language_archive);
use LanguageLayout qw(language_modules read_checked);
binmode STDOUT, ':encoding(UTF-8)';binmode STDERR, ':encoding(UTF-8)';
my($app)=@ARGV;my $state=eval {
 die "缺少应用路径\n" unless defined $app;
 my $name=select_language_archive($app);my $archive=open_asar("$app/Contents/Resources/$name",'read');
 my($f,$idx,$base)=@$archive{qw(fh index base)};
 my($patched,$original)=(0,0);
 for my $module(language_modules($idx,$f,$base)) {
  my $module_name=$module->{name};my $data=read_checked($f,$base,$module->{entry},"webview/assets/$module_name");
  print "检查界面包：$name；模块：$module_name（文件与分块摘要通过）\n";
  $patched+=()=$data=~/!0\/\*offline-zh\*\//g;
  $original+=()=$data=~/\?\.get\((["`])enable_i18n\1,!1\)/g;
 }
 print "已知补丁标记数：$patched；原始语言开关数：$original\n";
 $patched==1 && $original==0 ? 0 : $patched==0 && $original==1 ? 1 : 2;
};
if($@){print STDERR $@;exit 2;}exit $state;
