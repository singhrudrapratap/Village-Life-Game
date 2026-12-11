extends Node
## Procedural legal voice blip & SFX synthesizer (AudioStreamWAV) per VOICE_ASSETS.md.
## Zero third-party copyrighted audio required; optionally loads .wav/.ogg from assets/audio/voice/.

const SAMPLE_RATE: int = 22050

# Voice profile parameters: [base_hz, duration_sec, waveform, harmonic_mix]
const VOICE_PROFILES: Dictionary = {
	"elder": [146.8, 0.085, "sine_tri", 0.35],
	"adult_male": [185.0, 0.068, "square_sine", 0.25],
	"adult_female": [261.6, 0.065, "tri_sine", 0.3],
	"child": [392.0, 0.052, "sine_pluck", 0.2],
	"gruff": [123.5, 0.078, "saw_square", 0.4],
	"cheerful": [311.1, 0.058, "tri_pluck", 0.28],
	"mysterious": [220.0, 0.095, "sine_partial", 0.45],
	"traveler": [233.1, 0.065, "tri_sine", 0.3],
}

var voice_enabled: bool = true
var sfx_enabled: bool = true

var _voice_player: AudioStreamPlayer = null
var _sfx_player: AudioStreamPlayer = null
var _cached_blips: Dictionary = {}
var _cached_chimes: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _last_blip_msec: int = 0


func _ready() -> void:
	_rng.seed = 90210
	process_mode = Node.PROCESS_MODE_ALWAYS

	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "VoicePlayer"
	_voice_player.volume_db = -8.0
	add_child(_voice_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "SfxPlayer"
	_sfx_player.volume_db = -7.0
	add_child(_sfx_player)

	_pregenerate_streams()


func play_voice_blip(profile_id: String = "adult_male", min_interval_ms: int = 55) -> void:
	if not voice_enabled or _voice_player == null:
		return
	var now := Time.get_ticks_msec()
	if now - _last_blip_msec < min_interval_ms:
		return
	_last_blip_msec = now

	var key := profile_id if VOICE_PROFILES.has(profile_id) else "adult_male"
	var custom_path := "res://assets/audio/voice/%s.wav" % key
	if ResourceLoader.exists(custom_path):
		var custom_stream := load(custom_path) as AudioStream
		if custom_stream != null:
			_voice_player.stream = custom_stream
			_voice_player.pitch_scale = _rng.randf_range(0.95, 1.06)
			_voice_player.play()
			return

	var stream: AudioStreamWAV = _cached_blips.get(key)
	if stream != null:
		_voice_player.stream = stream
		_voice_player.pitch_scale = _rng.randf_range(0.92, 1.09)
		_voice_player.play()


func play_sfx(sfx_id: String) -> void:
	if not sfx_enabled or _sfx_player == null:
		return
	var stream: AudioStreamWAV = _cached_chimes.get(sfx_id)
	if stream != null:
		_sfx_player.stream = stream
		_sfx_player.pitch_scale = 1.0
		_sfx_player.play()


func has_voice_profile(profile_id: String) -> bool:
	return _cached_blips.has(profile_id)


func _pregenerate_streams() -> void:
	for profile_id in VOICE_PROFILES.keys():
		var cfg: Array = VOICE_PROFILES[profile_id]
		_cached_blips[profile_id] = _synthesize_blip(
			float(cfg[0]),
			float(cfg[1]),
			str(cfg[2]),
			float(cfg[3])
		)

	_cached_chimes["quest_accept"] = _synthesize_chime([392.0, 523.25], 0.11)
	_cached_chimes["quest_complete"] = _synthesize_chime([523.25, 659.25, 783.99], 0.12)
	_cached_chimes["ui_click"] = _synthesize_blip(620.0, 0.032, "sine_pluck", 0.1)


func _synthesize_blip(freq: float, duration: float, mode: String, harmonic_mix: float) -> AudioStreamWAV:
	var sample_count := maxi(128, int(round(SAMPLE_RATE * duration)))
	var pcm := PackedByteArray()
	pcm.resize(sample_count * 2)

	for i in range(sample_count):
		var t := float(i) / float(SAMPLE_RATE)
		var norm := float(i) / float(sample_count)
		# Smooth attack and exponential decay envelope to prevent clicks.
		var attack := minf(1.0, norm / 0.14)
		var decay := pow(maxf(0.0, 1.0 - norm), 1.45)
		var env := attack * decay

		var phase := t * freq * TAU
		var base := sin(phase)
		var wave := base

		match mode:
			"sine_tri":
				var tri := 2.0 * absf(2.0 * fposmod(t * freq, 1.0) - 1.0) - 1.0
				wave = lerpf(base, tri, harmonic_mix)
			"square_sine":
				var sq := 0.65 if sin(phase) >= 0.0 else -0.65
				wave = lerpf(base, sq, harmonic_mix)
			"tri_sine":
				var tri2 := 2.0 * absf(2.0 * fposmod(t * freq, 1.0) - 1.0) - 1.0
				wave = lerpf(tri2, base, 0.55) + 0.15 * sin(phase * 2.0)
			"saw_square":
				var saw := 2.0 * fposmod(t * freq, 1.0) - 1.0
				var sq2 := 0.7 if sin(phase) >= 0.0 else -0.7
				wave = lerpf(sq2, saw, harmonic_mix)
			"sine_pluck":
				wave = base * 0.78 + sin(phase * 2.0) * 0.22 * (1.0 - norm)
			"tri_pluck":
				var tri3 := 2.0 * absf(2.0 * fposmod(t * freq * (1.0 + 0.08 * norm), 1.0) - 1.0) - 1.0
				wave = lerpf(base, tri3, 0.5)
			"sine_partial":
				wave = base * 0.65 + sin(phase * 1.5) * harmonic_mix * 0.5

		var sample_int := clampi(int(round(wave * env * 14000.0)), -32767, 32767)
		pcm[i * 2] = sample_int & 0xFF
		pcm[i * 2 + 1] = (sample_int >> 8) & 0xFF

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = pcm
	return stream


func _synthesize_chime(notes: Array, note_dur: float) -> AudioStreamWAV:
	var note_samples := int(round(SAMPLE_RATE * note_dur))
	var total_samples := note_samples * notes.size()
	var pcm := PackedByteArray()
	pcm.resize(total_samples * 2)

	for n_idx in range(notes.size()):
		var freq := float(notes[n_idx])
		var offset := n_idx * note_samples
		for i in range(note_samples):
			var t := float(i) / float(SAMPLE_RATE)
			var norm := float(i) / float(note_samples)
			var env := minf(1.0, norm / 0.08) * pow(maxf(0.0, 1.0 - norm), 1.3)
			var wave := sin(t * freq * TAU) * 0.75 + sin(t * freq * 2.0 * TAU) * 0.25
			var sample_int := clampi(int(round(wave * env * 14000.0)), -32767, 32767)
			var idx := (offset + i) * 2
			pcm[idx] = sample_int & 0xFF
			pcm[idx + 1] = (sample_int >> 8) & 0xFF

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = pcm
	return stream
