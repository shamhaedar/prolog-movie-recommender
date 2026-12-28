
:- ensure_loaded(database).

max_results(10).


start :-
    nl, write('=== Movie & Series Recommender ==='), nl,
    ask_type(Type),
    ask_genres(Genres),
    ask_rating(MinRating),
    recommend(Type, Genres, MinRating, Results),
    show_results(Results, Genres),
    ask_again.

member_of(X, [X|_]) :- !.
member_of(X, [_|T]) :- member_of(X, T).

% matches(UserGenres, ItemGenres, Common): genres found in both lists.
matches([], _, []).
matches([G|Rest], ItemGenres, [G|Common]) :-
    member_of(G, ItemGenres), !,
    matches(Rest, ItemGenres, Common).
matches([_|Rest], ItemGenres, Common) :-
    matches(Rest, ItemGenres, Common).

% list_length(List, N)
list_length([], 0).
list_length([_|T], N) :-
    list_length(T, N0),
    N is N0 + 1.


take(0, _, []) :- !.
take(_, [], []) :- !.
take(N, [H|T], [H|R]) :-
    N1 is N - 1,
    take(N1, T, R).

all_valid([], _).
all_valid([H|T], Allowed) :-
    member_of(H, Allowed),
    all_valid(T, Allowed).




match_score(UserGenres, ItemGenres, Score) :-
    matches(UserGenres, ItemGenres, Common),
    list_length(Common, C),
    list_length(UserGenres, Total),
    Total > 0,
    Score is round(C * 100 / Total).

type_matches(both, _) :- !.
type_matches(Type, Type).

recommend(Type, Genres, MinRating, Results) :-
    findall(r(Score, Rating, Name, ItemType, Year, ItemGenres),
            ( item(Name, ItemType, ItemGenres, Year, Rating),
              type_matches(Type, ItemType),
              Rating >= MinRating,
              match_score(Genres, ItemGenres, Score),
              Score > 0 ),
            All),
    sort(0, @>=, All, Results).

show_results([], _) :- !,
    nl, write('No matches found. Try a lower rating or other genres.'), nl.
show_results(Results, UserGenres) :-
    list_length(Results, Found),
    max_results(Max),
    take(Max, Results, Top),
    list_length(Top, Shown),
    format("~nFound ~w matches. Showing the top ~w:~n~n", [Found, Shown]),
    print_items(Top, 1, UserGenres).

print_items([], _, _).
print_items([r(Score, Rating, Name, Type, Year, Genres)|Rest], N, UserGenres) :-
    matches(UserGenres, Genres, Common),
    atomic_list_concat(Common, ', ', CommonText),
    format("~w. ~w (~w) [~w]~n", [N, Name, Year, Type]),
    format("   Match: ~w% (~w) | Rating: ~1f~n", [Score, CommonText, Rating]),
    N1 is N + 1,
    print_items(Rest, N1, UserGenres).

read_answer(Answer) :-
    flush_output,
    read_line_to_string(user_input, Line),
    (   Line == end_of_file
    ->  nl, halt
    ;   normalize_space(string(Clean), Line),
        string_lower(Clean, Answer)
    ).

ask_type(Type) :-
    nl, write('What do you want to watch? (1 = movie, 2 = series, 3 = both): '),
    read_answer(A),
    (   type_choice(A, Type)
    ->  true
    ;   write('Invalid choice, try again.'), nl,
        ask_type(Type)
    ).

type_choice("1", movie).
type_choice("2", series).
type_choice("3", both).


available_genres(Genres) :-
    findall(G, (item(_, _, L, _, _), member(G, L)), All),
    sort(All, Genres).

ask_genres(Genres) :-
    available_genres(Available),
    atomic_list_concat(Available, ', ', Text),
    format("~nAvailable genres: ~w~n", [Text]),
    write('Your favorite genres (separated by commas): '),
    read_answer(A),
    split_string(A, ",", " ", Parts),
    to_genres(Parts, List0),
    sort(List0, List),
    (   List \== [], all_valid(List, Available)
    ->  Genres = List
    ;   write('Please choose only from the available genres.'), nl,
        ask_genres(Genres)
    ).

to_genres([], []).
to_genres([""|T], R) :- !,
    to_genres(T, R).
to_genres([S|T], [G|R]) :-
    split_string(S, "- ", "", Words),
    atomic_list_concat(Words, '_', G),
    to_genres(T, R).

ask_rating(Min) :-
    nl, write('Lowest acceptable rating (0 - 10): '),
    read_answer(A),
    (   number_string(N, A), N >= 0, N =< 10
    ->  Min = N
    ;   write('Enter a number between 0 and 10.'), nl,
        ask_rating(Min)
    ).

ask_again :-
    nl, write('Search again? (y/n): '),
    read_answer(A),
    (   A == "y"
    ->  start
    ;   write('Enjoy watching!'), nl
    ).
