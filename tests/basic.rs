#[test]
#[allow(non_snake_case)]
fn BasicAddition() {
    assert_eq!(hello::add(2, 3), 5);
}

#[test]
fn negative_numbers() {
    assert_eq!(hello::add(-5, 2), -3);
}
