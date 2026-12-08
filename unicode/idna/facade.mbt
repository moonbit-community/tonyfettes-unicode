///|
pub(all) suberror IdnaError {
  PunycodeError(@legacy_punycode.PunycodeError)
  DisallowedCodePoint(cp~ : Int32)
  InvalidLabel(String)
  InvalidHyphen
  LabelTooLong
  DomainTooLong
  EmptyLabel
  InvalidBidi
  InvalidJoiner
  InvalidContextO(cp~ : Int32)
  InvalidAcePrefix
  LeadingCombiningMark
}

///|
#deprecated("Use `Show::to_string` instead", skip_current_package=true)
#doc(hidden)
pub extend IdnaError with Show::{to_string}

///|
#deprecated("Use `Show::output` instead", skip_current_package=true)
#doc(hidden)
pub extend IdnaError with Show::{output}

///|
pub impl Show for IdnaError with fn output(self, logger) {
  match self {
    PunycodeError(error) => logger.write_string("PunycodeError(\{error})")
    DisallowedCodePoint(cp~) =>
      logger.write_string("DisallowedCodePoint(cp=\{cp.to_string()})")
    InvalidLabel(label) =>
      logger.write_string("InvalidLabel(\{label.to_string()})")
    InvalidHyphen => logger.write_string("InvalidHyphen")
    LabelTooLong => logger.write_string("LabelTooLong")
    DomainTooLong => logger.write_string("DomainTooLong")
    EmptyLabel => logger.write_string("EmptyLabel")
    InvalidBidi => logger.write_string("InvalidBidi")
    InvalidJoiner => logger.write_string("InvalidJoiner")
    InvalidContextO(cp~) =>
      logger.write_string("InvalidContextO(cp=\{cp.to_string()})")
    InvalidAcePrefix => logger.write_string("InvalidAcePrefix")
    LeadingCombiningMark => logger.write_string("LeadingCombiningMark")
  }
}

///|
fn legacy_punycode_error(
  error : @punycode_impl.PunycodeError,
) -> @legacy_punycode.PunycodeError {
  match error {
    @punycode_impl.Overflow => @legacy_punycode.Overflow
    @punycode_impl.InvalidInput => @legacy_punycode.InvalidInput
    @punycode_impl.BadInput => @legacy_punycode.BadInput
  }
}

///|
fn legacy_error(error : @impl.IdnaError) -> IdnaError {
  match error {
    @impl.PunycodeError(error) => PunycodeError(legacy_punycode_error(error))
    @impl.DisallowedCodePoint(cp~) => DisallowedCodePoint(cp~)
    @impl.InvalidLabel(label) => InvalidLabel(label)
    @impl.InvalidHyphen => InvalidHyphen
    @impl.LabelTooLong => LabelTooLong
    @impl.DomainTooLong => DomainTooLong
    @impl.EmptyLabel => EmptyLabel
    @impl.InvalidBidi => InvalidBidi
    @impl.InvalidJoiner => InvalidJoiner
    @impl.InvalidContextO(cp~) => InvalidContextO(cp~)
    @impl.InvalidAcePrefix => InvalidAcePrefix
    @impl.LeadingCombiningMark => LeadingCombiningMark
  }
}

///|
pub fn to_ascii(
  domain : String,
  use_std3_ascii_rules~ : Bool = true,
  check_hyphens~ : Bool = true,
  check_bidi~ : Bool = true,
  check_joiners~ : Bool = true,
  check_idna2008~ : Bool = false,
  check_contexto~ : Bool = false,
  verify_dns_length~ : Bool = true,
) -> String raise IdnaError {
  @impl.to_ascii(
    domain,
    use_std3_ascii_rules~,
    check_hyphens~,
    check_bidi~,
    check_joiners~,
    check_idna2008~,
    check_contexto~,
    verify_dns_length~,
  ) catch {
    error => raise legacy_error(error)
  }
}

///|
pub fn to_unicode(
  domain : String,
  use_std3_ascii_rules~ : Bool = true,
  check_hyphens~ : Bool = true,
  check_bidi~ : Bool = true,
  check_joiners~ : Bool = true,
  check_idna2008~ : Bool = false,
  check_contexto~ : Bool = false,
) -> String raise IdnaError {
  @impl.to_unicode(
    domain,
    use_std3_ascii_rules~,
    check_hyphens~,
    check_bidi~,
    check_joiners~,
    check_idna2008~,
    check_contexto~,
  ) catch {
    error => raise legacy_error(error)
  }
}
