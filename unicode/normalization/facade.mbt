///|
pub using @impl {nfc, nfd, nfkc, nfkd}

///|
#derive(Eq)
pub(all) enum NormalizationForm {
  NFD
  NFC
  NFKD
  NFKC
}

///|
#deprecated("Use `==` instead", skip_current_package=true)
#doc(hidden)
pub extend NormalizationForm with Eq::{equal}

///|
#deprecated("Use `!=` instead", skip_current_package=true)
#doc(hidden)
pub extend NormalizationForm with Eq::{not_equal}

///|
#deprecated("Use `Show::to_string` instead", skip_current_package=true)
#doc(hidden)
pub extend NormalizationForm with Show::{to_string}

///|
#deprecated("Use `Show::output` instead", skip_current_package=true)
#doc(hidden)
pub extend NormalizationForm with Show::{output}

///|
pub impl Show for NormalizationForm with fn output(self, logger) {
  match self {
    NFD => logger.write_string("NFD")
    NFC => logger.write_string("NFC")
    NFKD => logger.write_string("NFKD")
    NFKC => logger.write_string("NFKC")
  }
}

///|
fn NormalizationForm::to_impl(
  self : NormalizationForm,
) -> @impl.NormalizationForm {
  match self {
    NFD => @impl.NFD
    NFC => @impl.NFC
    NFKD => @impl.NFKD
    NFKC => @impl.NFKC
  }
}

///|
pub fn normalize(s : StringView, form : NormalizationForm) -> String {
  @impl.normalize(s, form.to_impl())
}

///|
pub fn is_normalized(s : StringView, form : NormalizationForm) -> Bool {
  @impl.is_normalized(s, form.to_impl())
}
