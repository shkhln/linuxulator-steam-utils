#!/usr/bin/env ruby
# encoding: UTF-8

require 'fileutils'
require_relative '../bin/.utils'

args_terminator = ARGV.find_index('--')
if !args_terminator
  perr "Expected --, received #{ARGV.inspect}"
  exit(1)
end

steam_command = ARGV[(args_terminator + 1)..-1]
if !(steam_command.first =~ /steamrt64\/steam$/)
  perr "Expected steamrt64/steam, received #{steam_command.inspect}"
  exit(1)
end

slr_sniper_path = File.join(STEAM_ROOT_PATH, 'steamrt64/pv-runtime/steam-runtime-steamrt')
if !slr_sniper_path
  perr "Unable to find steam-runtime"
  exit(1)
end

bin_path = [
  File.join(LSU_IN_CHROOT, 'lxbin-chroot'),
  '/bin'
].compact.join(':')

library_path = [
  File.join(LSU_IN_CHROOT, 'lib64/steam'),
  File.join(LSU_IN_CHROOT, 'lib64/fakenm'), # ?
  File.join(LSU_IN_CHROOT, 'lib64/fakepulse'),
  File.join(LSU_IN_CHROOT, 'lib64/fakeudev'),
  File.join(LSU_IN_CHROOT, 'lib64'),
  File.join(STEAM_ROOT_PATH, 'steamrt64'),
  '/lib/x86_64-linux-gnu',
  '/lib/x86_64-linux-gnu/nss',
].join(':')

preload = [
  'steamfix.so',
  'libSegFault.so',
  ENV['STEAM_LD_PRELOAD']
].compact.join(':')

ENV['LSU_LINUX_LD_LIBRARY_PATH'] = library_path
ENV['LSU_LINUX_LD_PRELOAD']      = preload
ENV['LSU_LINUX_PATH']            = bin_path

ENV['STEAM_EXTRA_COMPAT_TOOLS_PATHS'] =
  [File.join(LSU_IN_CHROOT, 'tools'), ENV['STEAM_EXTRA_COMPAT_TOOLS_PATHS']].compact.join(':')

# ?
PID_FILE = File.join(ENV['HOME'], '.steam/steam.pid')
File.unlink(PID_FILE) rescue nil

exec(File.expand_path('../bin/lsu-run-in-chroot', __dir__), slr_sniper_path, *steam_command)
