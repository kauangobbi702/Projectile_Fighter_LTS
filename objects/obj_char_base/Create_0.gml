#region Variáveis

//Variável de estado
estado = noone;

//Variável pra velocidade de movimento
move_speed = 5;

//Variável para o CD do dash
dash_cd = 30;

//Variável pra saber se pode atacar
pode_atk = true;

//Variável de delay para o ataque sair
atk_timer = 0;

//Variável de delay para ir pra próxima parte do combo
combo_delay_timer = 15;

//variável de debug pra saber em qual estado eu estou
qual_estado = noone;

//Variável de buffer de ataque
atk_buffer_timer = 0;

//Variável do tempo restante pro personagem continuar o combo
combo_window = 0;

#endregion

#region Métodos

pega_input = function()
{
	//esquerda no A e na setinha
	keyboard_set_map(ord("A"), vk_left);
	//definindo o input numa variável
	left = keyboard_check(vk_left);
	
	//direita no D e na setinha
	keyboard_set_map(ord("D"), vk_right);
	//definindo o input numa variável
	right = keyboard_check(vk_right);
	
	//Cima no W e na setinha
	keyboard_set_map(ord("W"), vk_up);
	//definindo o input numa variável
	up = keyboard_check(vk_up);
	
	//Baixo no S e na setinha
	keyboard_set_map(ord("S"), vk_down);
	//definindo o input numa variável
	down = keyboard_check(vk_down);
	
	//fazendo o dash
	dash = keyboard_check(vk_space);
	
	//fazendo o botão de ataque primário
	attack = mouse_check_button_pressed(mb_left);
}

troca_sprite = function(_spr = spr_char_base)
{
	if (sprite_index != _spr)
	{
		sprite_index = _spr;
		
		image_index = 0;
	}
}

olha_dir = function()
{
	image_angle = point_direction(x, y, mouse_x, mouse_y);
}

acabou_animacao = function()
{
	//pegando o quanto a imagem da animação avança por frame
	var _spd = sprite_get_speed(sprite_index) / FPS;
	//se eu cheguei no último frame de animação (o _spd faz passar do limite)
	if (image_index + _spd >= image_number)
	{
		//retorno true
		return true;
	}
}

movimento = function()
{
	//fazendo variáveis temporárias para o movimento horizontal e vertical
	//horizontal
	var _hmove = (right - left);
	
	//vertical
	var _vmove = (down - up);
	
	
	//fazendo movimento horizontal
	hsp = _hmove * move_speed;
	
	//fazendo o moveimento vertical
	vsp = _vmove * move_speed;
	
	//se estiver movendo na diagnoal, diminui a velocidade em ambos os eixos
	if (_hmove != 0 && _vmove != 0)
	{
		var _dist = sqrt(hsp*hsp + vsp*vsp);
		var _multiplicador = move_speed / _dist;
		
		hsp *= _multiplicador;
		vsp *= _multiplicador;
	}
	
	//x += hsp;
	//y += vsp;
	move_and_collide(hsp, vsp, obj_arena_base);
	
	pode_dash();
	
}

pode_dash = function()
{
	//diminuindo o cd do dash constantemente
	if (dash_cd > 0) dash_cd--;
	
	move_speed = lerp(move_speed, 5, 0.15);
	
	//usando o dash quando ele tá fora do cd e quando vc aperta o botão
	if (dash_cd == 0 && dash)
	{
		move_speed += 15;
		dash_cd = 30;

	}
}

atk_buffer = function()
{
	if (atk_buffer_timer > 0) atk_buffer_timer--;
	if (attack) atk_buffer_timer += 10;
}

pode_combo = function()
{
	if (combo_window > 0) combo_window--;
	if (attack) combo_window += 20;
}


combo_delay = function()
{
	if (combo_delay_timer > 0) combo_delay_timer--;
}

estado_idle = function()
{
	troca_sprite(spr_char_base);
	qual_estado = "idle";
	if (atk_buffer_timer && combo_delay_timer == 0) 
	{
		estado = ataque_1;
		pode_atk = true;
		combo_delay_timer = 5;
		combo_step = 0;
	}
}

ataque_1 = function()
{
	qual_estado = "ataque_1";
	if (pode_atk) troca_sprite(spr_char_base_atk1);
	//se tá liberado atacar, então:
	if (pode_atk && combo_delay_timer = 2)
	{
		var _proj = instance_create_layer(x, y, "Attacks", obj_proj_1_base)
		_proj.speed = 5;
		_proj.direction = point_direction(x, y, mouse_x, mouse_y);
		_proj.image_angle = _proj.direction;
		//fazendo não poder atacar pra não criar várias instâncias
		pode_atk = false;
		atk_buffer_timer = 0;
	}

	if (acabou_animacao()) troca_sprite(spr_char_base);
	
	if (combo_window == 0 && acabou_animacao())
	{
		estado = estado_idle;
		combo_delay_timer = 15;
	}
	
	if (atk_buffer_timer && pode_atk == false && combo_delay_timer == 0) 
	{
		pode_atk = true;
		estado = ataque_2;
		atk_timer = 30;
		combo_delay_timer = 3;

	}

}

ataque_2 = function()
{
	qual_estado = "ataque_2";
	

	
	//definindo a direção em que os projéteis irão sair
	var _proj_dir = point_direction(x, y, mouse_x, mouse_y);
	
	//definindo as variáveis pra usar no lengthdir
	//offset pra frente
	var _front_dist = 20;
	
	//offset pros lados
	var _side_dist = 20;
	
	//definindo a distância em que o primeiro projétil vai spawnar
	var _x1 = x + lengthdir_x(_front_dist, _proj_dir) + lengthdir_x(_side_dist, _proj_dir + 90);
	var _y1 = y + lengthdir_y(_front_dist, _proj_dir) + lengthdir_y(_side_dist, _proj_dir + 90);
	
	//definindo a distância em que o segundo projétil vai spawnar
	var _x2 = x + lengthdir_x(_front_dist, _proj_dir) + lengthdir_x(-_side_dist, _proj_dir + 90);
	var _y2 = y + lengthdir_y(_front_dist, _proj_dir) + lengthdir_y(-_side_dist, _proj_dir + 90);
	
	
	if(atk_buffer_timer && combo_step == 0 && pode_atk && combo_delay_timer == 0)
	{
		troca_sprite(spr_char_base_atk2);
		var _proj_1 = instance_create_layer(_x1, _y1, "Attacks", obj_proj_1_base);
		_proj_1.speed = 5;
		_proj_1.direction = _proj_dir;
		_proj_1.image_angle = _proj_dir;
		combo_step = 1;
		combo_delay_timer = 6;
		pode_atk = false;
	}
	
	if(combo_step = 1 && combo_delay_timer == 0 && pode_atk == false)
	{
		var _proj_2 = instance_create_layer(_x2, _y2, "Attacks", obj_proj_1_base)
		_proj_2.speed = 5;
		_proj_2.direction = _proj_dir;
		_proj_2.image_angle = _proj_dir;
		combo_step = 2;
		combo_delay_timer = 20;
	}
	
	if (acabou_animacao()) troca_sprite(spr_char_base);
	
	if (atk_buffer_timer && combo_delay_timer == 0 && combo_step = 2)
	{
		estado = ataque_3;
		pode_atk = true
		combo_delay_timer = 9;
	}
	
	if (acabou_animacao() && atk_buffer_timer == 0 && combo_window == 0) estado = estado_idle;
}

ataque_3 = function()
{
	troca_sprite(spr_char_base_atk3);
	
	var _fwd_dist = 48
	
	var _proj_dir = point_direction(x, y, mouse_x, mouse_y)
	
	var _x1 = x + lengthdir_x(_fwd_dist,_proj_dir);
	var _y1 = y + lengthdir_y(_fwd_dist,_proj_dir);
	
	if (combo_delay_timer == 0 && pode_atk)
	{

		var _proj = instance_create_layer(_x1, _y1, "Attacks", obj_proj_1_base);
		_proj.speed = 4;
		_proj.direction = _proj_dir;
		_proj.image_angle = _proj_dir;
		_proj.image_xscale = 4;
		_proj.image_yscale = 2;
		pode_atk = false;
	}
	
	if (acabou_animacao()) estado = estado_idle;
}

estado = estado_idle;

#endregion







