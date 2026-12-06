# namesex

Estimate the share of Brazilian election candidate records coded female for a
given first name. The reference data cover general and municipal elections
from 1998 to 2014. Use the lookup when the name appears in the data. Use the
spelling model to estimate a share for a name absent from the table.

```r
install.packages("pak")
pak::pak("appeler/namesex")
namesex::br_pol(c("Maria", "Antonio"))
namesex::br_pol_model(c("Maria", "Antonio"))
```

The [function reference](https://appeler.github.io/namesex/reference/) gives inputs and return values. The companion [namesexdata source guide](https://appeler.github.io/namesexdata/sources.html) describes the election records and provides counts for Brazil, Sweden, and India.

### Brazilian candidate model

`br_pol("Maria")` looks up the female share among candidates with that first
name. `br_pol_model("Maria")` estimates the share from spelling, including for
names absent from the table. Both refer to Brazilian election candidate records
from 1998 through 2014.

Earlier model fits used the female share and a constant as the two outcome
columns, which understated the training target for predominantly female names.
The corrected fit uses the male and female counts. To reproduce the comparison
and the bundled fit, run `Rscript data-raw/models/brazil_model.R` from the repo root.

On a fixed holdout of 14,402 normalized names (439,515 candidate records),
the mean squared probability error per candidate fell from 0.0831 with the
old target to 0.0446 with the corrected target. The mean corrected estimate
was 24.5%, compared with 17.4% recorded. The packaged model uses all names
after evaluation.

<!-- adjacent:start -->

## 🔗 Adjacent Repositories

- [appeler/namesexdata](https://github.com/appeler/namesexdata) — Data on international first names and sex of people with that name
- [appeler/naampy](https://github.com/appeler/naampy) — Infer Sociodemographic Characteristics from Names Using Indian Electoral Rolls
- [appeler/graphic_names](https://github.com/appeler/graphic_names) — Infer the gender of person with a particular first name using Google image search and Clarifai
- [appeler/instate](https://github.com/appeler/instate) — instate: predict the state of residence from last name using the indian electoral rolls
- [appeler/sound_names](https://github.com/appeler/sound_names) — Sound Names: Predict Race and Ethnicity Based on the Sequence of Sounds

_Powered by [Adjacent](https://github.com/gojiplus/adjacent)_

<!-- adjacent:end -->
