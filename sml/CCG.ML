structure CCG : sig
  datatype num = One | Bit0 of num | Bit1 of num
  val plus_num : num -> num -> num
  datatype int = Zero_int | Pos of num | Neg of num
  val uminus_int : int -> int
  val one_int : int
  val bitM : num -> num
  val dup : int -> int
  val plus_inta : int -> int -> int
  val sub : num -> num -> int
  val minus_int : int -> int -> int
  type 'a plus
  val plus : 'a plus -> 'a -> 'a -> 'a
  val plus_int : int plus
  type 'a zero
  val zero : 'a zero -> 'a
  val zero_int : int zero
  type 'a semigroup_add
  val plus_semigroup_add : 'a semigroup_add -> 'a plus
  type 'a monoid_add
  val semigroup_add_monoid_add : 'a monoid_add -> 'a semigroup_add
  val zero_monoid_add : 'a monoid_add -> 'a zero
  val semigroup_add_int : int semigroup_add
  val monoid_add_int : int monoid_add
  type 'a equal
  val equal : 'a equal -> 'a -> 'a -> bool
  val equal_literal : string equal
  datatype direction = Forward | Backward
  val equal_direction : direction -> direction -> bool
  datatype 'a category = Atom of 'a |
    Slash of direction * 'a category * 'a category
  val eq : 'a equal -> 'a -> 'a -> bool
  val equal_categorya : 'a equal -> 'a category -> 'a category -> bool
  val equal_category : 'a equal -> 'a category equal
  datatype nat = Zero_nat | Suc of nat
  datatype calculus = T | TB | TBX
  val id : 'a -> 'a
  val less_nat : nat -> nat -> bool
  val less_eq_nat : nat -> nat -> bool
  val upt : nat -> nat -> nat list
  val drop : nat -> 'a list -> 'a list
  val maps : ('a -> 'b list) -> 'a list -> 'b list
  val take : nat -> 'a list -> 'a list
  val foldr : ('a -> 'b -> 'b) -> 'a list -> 'b -> 'b
  val member : 'a equal -> 'a list -> 'a -> bool
  val list_ex : ('a -> bool) -> 'a list -> bool
  val remdups : 'a equal -> 'a list -> 'a list
  val map : ('a -> 'b) -> 'a list -> 'b list
  val opposite : direction -> direction
  val raises : 'a equal -> 'a category -> 'a category -> bool
  val plus_nat : nat -> nat -> nat
  val one_nat : nat
  val nat_of_num : num -> nat
  val tip : 'a category -> 'a
  val assignments :
    ('a -> 'b category list) -> 'a list -> ('b category list) list
  val equal_calculus : calculus -> calculus -> bool
  val length_tailrec : 'a list -> nat -> nat
  val size_list : 'a list -> nat
  val enumerate_depth : 'a list -> nat -> ('a category -> bool) -> bool
  val times_nat : nat -> nat -> nat
  val enumerate_subcategories : 'a category -> 'a category list
  val enumerate_vocabulary :
    'a equal -> 'a category list -> 'a category -> 'a category list
  val enumerate_atoms : 'a equal -> 'a category list -> 'a category -> 'a list
  val mark_bound : 'a equal -> 'a category list -> 'a category -> nat
  val equal_nat : nat -> nat -> bool
  val composition_allowed : calculus -> direction -> direction -> bool
  val directed_results :
    'a equal ->
      calculus -> direction -> 'a category -> 'a category -> 'a category list
  val binary_results :
    'a equal -> calculus -> 'a category -> 'a category -> 'a category list
  val search :
    'a equal ->
      calculus ->
        nat ->
          (('a category -> bool) -> bool) ->
            'a category list -> 'a category -> bool
  val depth_bounded_search :
    'a equal -> calculus -> 'a category list -> 'a category -> bool
  val enumerate_closure : 'a category list -> 'a category list
  val local_candidates :
    'a equal -> calculus -> 'a category list -> 'a category -> 'a category list
  val over : 'a category list -> ('a category -> bool) -> bool
  val subformula_search :
    'a equal -> calculus -> 'a category list -> 'a category -> bool
  val sum_list : 'a monoid_add -> 'a list -> 'a
  val equal_num : num -> num -> bool
  val equal_int : int -> int -> bool
  val weight : 'a equal -> 'a -> 'a category -> int
  val list_all : ('a -> bool) -> 'a list -> bool
  val balanced : 'a equal -> 'a category list -> 'a category -> bool
  val decide : 'a equal -> calculus -> 'a category list -> 'a category -> bool
  val parse :
    'b equal ->
      calculus -> ('a -> 'b category list) -> 'b category -> 'a list -> bool
  val full_string : calculus -> string category list -> string category -> bool
  val check_string : calculus -> string category list -> string category -> bool
  val parse_string :
    calculus ->
      ('a -> string category list) -> string category -> 'a list -> bool
end = struct

datatype num = One | Bit0 of num | Bit1 of num;

fun plus_num One One = Bit0 One
  | plus_num One (Bit0 n) = Bit1 n
  | plus_num One (Bit1 n) = Bit0 (plus_num n One)
  | plus_num (Bit0 m) One = Bit1 m
  | plus_num (Bit0 m) (Bit0 n) = Bit0 (plus_num m n)
  | plus_num (Bit0 m) (Bit1 n) = Bit1 (plus_num m n)
  | plus_num (Bit1 m) One = Bit0 (plus_num m One)
  | plus_num (Bit1 m) (Bit0 n) = Bit1 (plus_num m n)
  | plus_num (Bit1 m) (Bit1 n) = Bit0 (plus_num (plus_num m n) One);

datatype int = Zero_int | Pos of num | Neg of num;

fun uminus_int Zero_int = Zero_int
  | uminus_int (Pos m) = Neg m
  | uminus_int (Neg m) = Pos m;

val one_int : int = Pos One;

fun bitM One = One
  | bitM (Bit0 n) = Bit1 (bitM n)
  | bitM (Bit1 n) = Bit1 (Bit0 n);

fun dup Zero_int = Zero_int
  | dup (Pos n) = Pos (Bit0 n)
  | dup (Neg n) = Neg (Bit0 n);

fun plus_inta k Zero_int = k
  | plus_inta Zero_int l = l
  | plus_inta (Pos m) (Pos n) = Pos (plus_num m n)
  | plus_inta (Pos m) (Neg n) = sub m n
  | plus_inta (Neg m) (Pos n) = sub n m
  | plus_inta (Neg m) (Neg n) = Neg (plus_num m n)
and sub One One = Zero_int
  | sub (Bit0 m) One = Pos (bitM m)
  | sub (Bit1 m) One = Pos (Bit0 m)
  | sub One (Bit0 n) = Neg (bitM n)
  | sub One (Bit1 n) = Neg (Bit0 n)
  | sub (Bit0 m) (Bit0 n) = dup (sub m n)
  | sub (Bit1 m) (Bit1 n) = dup (sub m n)
  | sub (Bit1 m) (Bit0 n) = plus_inta (dup (sub m n)) one_int
  | sub (Bit0 m) (Bit1 n) = minus_int (dup (sub m n)) one_int
and minus_int k Zero_int = k
  | minus_int Zero_int l = uminus_int l
  | minus_int (Pos m) (Pos n) = sub m n
  | minus_int (Pos m) (Neg n) = Pos (plus_num m n)
  | minus_int (Neg m) (Pos n) = Neg (plus_num m n)
  | minus_int (Neg m) (Neg n) = sub n m;

type 'a plus = {plus : 'a -> 'a -> 'a};
val plus = #plus : 'a plus -> 'a -> 'a -> 'a;

val plus_int = {plus = plus_inta} : int plus;

type 'a zero = {zero : 'a};
val zero = #zero : 'a zero -> 'a;

val zero_int = {zero = Zero_int} : int zero;

type 'a semigroup_add = {plus_semigroup_add : 'a plus};
val plus_semigroup_add = #plus_semigroup_add : 'a semigroup_add -> 'a plus;

type 'a monoid_add =
  {semigroup_add_monoid_add : 'a semigroup_add, zero_monoid_add : 'a zero};
val semigroup_add_monoid_add = #semigroup_add_monoid_add :
  'a monoid_add -> 'a semigroup_add;
val zero_monoid_add = #zero_monoid_add : 'a monoid_add -> 'a zero;

val semigroup_add_int = {plus_semigroup_add = plus_int} : int semigroup_add;

val monoid_add_int =
  {semigroup_add_monoid_add = semigroup_add_int, zero_monoid_add = zero_int} :
  int monoid_add;

type 'a equal = {equal : 'a -> 'a -> bool};
val equal = #equal : 'a equal -> 'a -> 'a -> bool;

val equal_literal = {equal = (fn a => fn b => ((a : string) = b))} :
  string equal;

datatype direction = Forward | Backward;

fun equal_direction Forward Backward = false
  | equal_direction Backward Forward = false
  | equal_direction Backward Backward = true
  | equal_direction Forward Forward = true;

datatype 'a category = Atom of 'a |
  Slash of direction * 'a category * 'a category;

fun eq A_ a b = equal A_ a b;

fun equal_categorya A_ (Atom x1) (Slash (x21, x22, x23)) = false
  | equal_categorya A_ (Slash (x21, x22, x23)) (Atom x1) = false
  | equal_categorya A_ (Slash (x21, x22, x23)) (Slash (y21, y22, y23)) =
    equal_direction x21 y21 andalso
      (equal_categorya A_ x22 y22 andalso equal_categorya A_ x23 y23)
  | equal_categorya A_ (Atom x1) (Atom y1) = eq A_ x1 y1;

fun equal_category A_ = {equal = equal_categorya A_} : 'a category equal;

datatype nat = Zero_nat | Suc of nat;

datatype calculus = T | TB | TBX;

fun id x = (fn xa => xa) x;

fun less_nat n Zero_nat = false
  | less_nat m (Suc n) = less_eq_nat m n
and less_eq_nat Zero_nat n = true
  | less_eq_nat (Suc m) n = less_nat m n;

fun upt i j = (if less_nat i j then i :: upt (Suc i) j else []);

fun drop n [] = []
  | drop n (x :: xs) = (case n of Zero_nat => x :: xs | Suc m => drop m xs);

fun maps f [] = []
  | maps f (x :: xs) = f x @ maps f xs;

fun take n [] = []
  | take n (x :: xs) = (case n of Zero_nat => [] | Suc m => x :: take m xs);

fun foldr f [] = id
  | foldr f (x :: xs) = f x o foldr f xs;

fun member A_ [] y = false
  | member A_ (x :: xs) y = eq A_ x y orelse member A_ xs y;

fun list_ex p [] = false
  | list_ex p (x :: xs) = p x orelse list_ex p xs;

fun remdups A_ [] = []
  | remdups A_ (x :: xs) =
    (if member A_ xs x then remdups A_ xs else x :: remdups A_ xs);

fun map f [] = []
  | map f (x21 :: x22) = f x21 :: map f x22;

fun opposite Forward = Backward
  | opposite Backward = Forward;

fun raises A_ a (Atom p) = equal_categorya A_ a (Atom p)
  | raises A_ a (Slash (d, x, y)) =
    equal_categorya A_ a (Slash (d, x, y)) orelse
      (case y of Atom _ => false
        | Slash (e, u, v) =>
          equal_direction e (opposite d) andalso
            (equal_categorya A_ u x andalso raises A_ a v));

fun plus_nat Zero_nat n = n
  | plus_nat (Suc m) n = plus_nat m (Suc n);

val one_nat : nat = Suc Zero_nat;

fun nat_of_num One = one_nat
  | nat_of_num (Bit0 n) = let
                            val m = nat_of_num n;
                          in
                            plus_nat m m
                          end
  | nat_of_num (Bit1 n) = let
                            val m = nat_of_num n;
                          in
                            Suc (plus_nat m m)
                          end;

fun tip (Atom a) = a
  | tip (Slash (d, x, y)) = tip y;

fun assignments l [] = [[]]
  | assignments l (w :: ws) =
    maps (fn c => map (fn a => c :: a) (assignments l ws)) (l w);

fun equal_calculus TB TBX = false
  | equal_calculus TBX TB = false
  | equal_calculus T TBX = false
  | equal_calculus TBX T = false
  | equal_calculus T TB = false
  | equal_calculus TB T = false
  | equal_calculus TBX TBX = true
  | equal_calculus TB TB = true
  | equal_calculus T T = true;

fun length_tailrec [] n = n
  | length_tailrec (x :: xs) n = length_tailrec xs (Suc n);

fun size_list xs = length_tailrec xs Zero_nat;

fun enumerate_depth a Zero_nat p = list_ex (fn aa => p (Atom aa)) a
  | enumerate_depth a (Suc n) p =
    enumerate_depth a n p orelse
      enumerate_depth a n
        (fn x =>
          enumerate_depth a n
            (fn y =>
              p (Slash (Forward, x, y)) orelse p (Slash (Backward, x, y))));

fun times_nat Zero_nat n = Zero_nat
  | times_nat (Suc m) n = plus_nat n (times_nat m n);

fun enumerate_subcategories (Atom a) = [Atom a]
  | enumerate_subcategories (Slash (d, x, y)) =
    Slash (d, x, y) :: enumerate_subcategories x @ enumerate_subcategories y;

fun enumerate_vocabulary A_ gamma s =
  remdups (equal_category A_) (maps enumerate_subcategories (s :: gamma));

fun enumerate_atoms A_ gamma s =
  remdups A_ (map tip (enumerate_vocabulary A_ gamma s));

fun mark_bound A_ gamma s =
  plus_nat (times_nat (nat_of_num (Bit1 (Bit0 (Bit0 One)))) (size_list gamma))
    (size_list (enumerate_vocabulary A_ gamma s));

fun equal_nat Zero_nat (Suc x2) = false
  | equal_nat (Suc x2) Zero_nat = false
  | equal_nat (Suc x2) (Suc y2) = equal_nat x2 y2
  | equal_nat Zero_nat Zero_nat = true;

fun composition_allowed m d e =
  equal_calculus m TBX orelse equal_calculus m TB andalso equal_direction d e;

fun directed_results A_ m d (Atom p) b = []
  | directed_results A_ m d (Slash (f, x, y)) b =
    (if equal_direction f d
      then (if equal_categorya A_ y b then [x] else []) @
             (case b of Atom _ => []
               | Slash (e, u, z) =>
                 (if composition_allowed m d e andalso equal_categorya A_ y u
                   then [Slash (e, x, z)] else []))
      else []);

fun binary_results A_ m a b =
  directed_results A_ m Forward a b @ directed_results A_ m Backward b a;

fun search A_ m Zero_nat e gamma c = false
  | search A_ m (Suc n) e gamma c =
    (if equal_nat (size_list gamma) one_nat
      then list_ex (fn a => raises A_ a c) gamma
      else list_ex
             (fn i =>
               e (fn a =>
                   search A_ m n e (take i gamma) a andalso
                     e (fn b =>
                         list_ex (fn u => raises A_ u c)
                           (binary_results A_ m a b) andalso
                           search A_ m n e (drop i gamma) b)))
             (upt one_nat (size_list gamma)));

fun depth_bounded_search A_ m gamma s =
  search A_ m (size_list gamma)
    (enumerate_depth (enumerate_atoms A_ gamma s)
      (times_nat (nat_of_num (Bit0 One)) (mark_bound A_ gamma s)))
    gamma s;

fun enumerate_closure v =
  v @ maps (fn x =>
             maps (fn y => [Slash (Forward, x, y), Slash (Backward, x, y)]) v)
        v;

fun local_candidates A_ m gamma s =
  let
    val v = enumerate_vocabulary A_ gamma s;
  in
    (if equal_calculus m T then v
      else remdups (equal_category A_) (enumerate_closure v))
  end;

fun over v p = list_ex p v;

fun subformula_search A_ m gamma s =
  search A_ m (size_list gamma) (over (local_candidates A_ m gamma s)) gamma s;

fun sum_list A_ xs =
  foldr (plus ((plus_semigroup_add o semigroup_add_monoid_add) A_)) xs
    (zero (zero_monoid_add A_));

fun equal_num (Bit0 x2) (Bit1 x3) = false
  | equal_num (Bit1 x3) (Bit0 x2) = false
  | equal_num One (Bit1 x3) = false
  | equal_num (Bit1 x3) One = false
  | equal_num One (Bit0 x2) = false
  | equal_num (Bit0 x2) One = false
  | equal_num (Bit1 x3) (Bit1 y3) = equal_num x3 y3
  | equal_num (Bit0 x2) (Bit0 y2) = equal_num x2 y2
  | equal_num One One = true;

fun equal_int Zero_int Zero_int = true
  | equal_int Zero_int (Pos l) = false
  | equal_int Zero_int (Neg l) = false
  | equal_int (Pos k) Zero_int = false
  | equal_int (Pos k) (Pos l) = equal_num k l
  | equal_int (Pos k) (Neg l) = false
  | equal_int (Neg k) Zero_int = false
  | equal_int (Neg k) (Pos l) = false
  | equal_int (Neg k) (Neg l) = equal_num k l;

fun weight A_ p (Atom a) = (if eq A_ p a then one_int else Zero_int)
  | weight A_ p (Slash (d, x, y)) = minus_int (weight A_ p x) (weight A_ p y);

fun list_all p [] = true
  | list_all p (x :: xs) = p x andalso list_all p xs;

fun balanced A_ g c =
  list_all
    (fn p =>
      equal_int (sum_list monoid_add_int (map (weight A_ p) g)) (weight A_ p c))
    (enumerate_atoms A_ g c);

fun decide A_ m gamma s =
  balanced A_ gamma s andalso
    (subformula_search A_ m gamma s orelse
      equal_calculus m TBX andalso
        (less_nat (nat_of_num (Bit0 One)) (size_list gamma) andalso
          depth_bounded_search A_ m gamma s));

fun parse B_ m l c ws = list_ex (fn g => decide B_ m g c) (assignments l ws);

fun full_string x = depth_bounded_search equal_literal x;

fun check_string x = decide equal_literal x;

fun parse_string x = parse equal_literal x;

end; (*struct CCG*)
