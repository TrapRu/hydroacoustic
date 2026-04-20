extends Node

var default_sfx_volume_db: float = 0.0

func play_sound(stream: AudioStream) -> AudioStreamPlayer:
	if stream == null:
		return
		
	var player = AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = default_sfx_volume_db
	
	# Важно: добавляем плеер в текущую корневую сцену, а не в глобальный рут, 
	# чтобы при смене уровня звуки корректно затухали и очищались.
	get_tree().root.add_child(player)
	
	player.play()
	
	# Подписываемся на сигнал окончания звука, чтобы плеер сам себя удалил
	player.finished.connect(player.queue_free)
	
	return player

func play_sound_set_volume(stream: AudioStream, volume: float) -> AudioStreamPlayer:
	if stream == null:
		return
		
	var player = AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume
	
	# Важно: добавляем плеер в текущую корневую сцену, а не в глобальный рут, 
	# чтобы при смене уровня звуки корректно затухали и очищались.
	get_tree().root.add_child(player)
	
	player.play()
	
	# Подписываемся на сигнал окончания звука, чтобы плеер сам себя удалил
	player.finished.connect(player.queue_free)
	
	return player
