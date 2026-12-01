class_name BattleResult
extends RefCounted

var battle_result: int = 0
var stat_increment: int = 0;
var player_stat: TakeoverStats
var enemy_stat: TakeoverStats

func _init(_battle_result: int, _player_stat: TakeoverStats, _enemy_stat: TakeoverStats) -> void:
	battle_result = _battle_result
	player_stat = _player_stat
	enemy_stat = _enemy_stat
