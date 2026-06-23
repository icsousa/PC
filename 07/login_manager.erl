-module(login_manager).
-export([start/0, create_account/2, close_account/2, login/2, logout/1, online/0]).

start() -> 
    Pid = spawn(fun() -> loop(#{}) end),
    register(?MODULE, Pid).

create_account(Username, Passwd) ->
    ?MODULE ! {create_account, Username, Passwd, self()},
    receive {?MODULE, Res} -> Res end.
    
close_account(Username, Passwd) ->
    ?MODULE ! {close_account, Username, Passwd, self()},
    receive {?MODULE, Res} -> Res end.

login(Username, Passwd) ->
    ?MODULE ! {login, Username, Passwd, self()},
    receive {?MODULE, Res} -> Res end.

logout(Username) ->
    ?MODULE ! {logout, Username, self()},
    receive {?MODULE, Res} -> Res end.

online() ->
    ?MODULE ! {online, self()},
    receive {?MODULE, Res} -> Res end.

%% server loop
loop(Map) ->
    receive
        % CRIAR CONTA
        {create_account, Username, Passwd, From} ->
            case maps:find(Username, Map) of
                error ->
                    From ! {?MODULE, ok},
                    % Adiciona o utilizador com o estado inicial de offline (false)
                    loop(maps:put(Username, {Passwd, false}, Map));
                {ok, _} ->
                    From ! {?MODULE, user_exists},
                    loop(Map)
             end;
             
        % FECHAR CONTA
        {close_account, Username, Passwd, From} ->
            case maps:find(Username, Map) of
                {ok, {Passwd, _IsOnline}} -> % A password tem de coincidir
                    From ! {?MODULE, ok},
                    loop(maps:remove(Username, Map));
                _ -> % Caso não exista ou a password esteja errada
                    From ! {?MODULE, invalid},
                    loop(Map)
            end;
            
        % LOGIN
        {login, Username, Passwd, From} ->
            case maps:find(Username, Map) of
                {ok, {Passwd, _IsOnline}} -> % A password tem de coincidir
                    From ! {?MODULE, ok},
                    loop(maps:put(Username, {Passwd, true}, Map)); % Muda para online (true)
                _ -> 
                    From ! {?MODULE, invalid},
                    loop(Map)
            end;
            
        % LOGOUT
        {logout, Username, From} ->
            case maps:find(Username, Map) of
                {ok, {Passwd, _IsOnline}} ->
                    From ! {?MODULE, ok},
                    loop(maps:put(Username, {Passwd, false}, Map)); % Muda para offline (false)
                _ -> 
                    % O enunciado diz que logout devolve sempre 'ok'
                    From ! {?MODULE, ok},
                    loop(Map)
            end;
            
        % ONLINE USERS
        {online, From} ->
            % Filtra o mapa (convertido em lista) procurando todos os utilizadores onde EstáOnline == true
            OnlineUsers = [User || {User, {_Pass, true}} <- maps:to_list(Map)],
            From ! {?MODULE, OnlineUsers},
            loop(Map)
    end.