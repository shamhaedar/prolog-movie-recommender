:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_parameters)).
:- use_module(library(http/http_json)).
:- ensure_loaded(main).

:- http_handler(root(.), home, []).

home(Request) :-
    http_reply_file('index.html', [], Request).

:- http_handler(root(api/genres), api_genres, []).

api_genres(_Request) :-
    available_genres(Genres),
    reply_json_dict(Genres).

server_port(Port) :-
    (   getenv('PORT', Text), atom_number(Text, Port)
    ->  true
    ;   Port = 8000
    ).

run :-
    server_port(Port),
    http_server(http_dispatch, [port(Port)]),
    thread_get_message(_).

:- http_handler(root(api/recommend), api_recommend, []).

api_recommend(Request) :-
    http_parameters(Request,
        [ type(Type, [oneof([movie, series, both]), default(both)]),
          genres(Text, [string]),
          rating(MinRating, [number, default(0)])
        ]),
    split_string(Text, ",", " ", Parts),
    to_genres(Parts, List),
    sort(List, Genres),
    recommend(Type, Genres, MinRating, All),
    max_results(Max),
    take(Max, All, Top),
    maplist(result_json, Top, Items),
    reply_json_dict(Items).

result_json(r(Score, Rating, Name, Type, Year, Genres),
            _{name: Name, type: Type, year: Year,
              rating: Rating, score: Score, genres: Genres}).

:- initialization(run, main).
