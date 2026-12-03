## Name Sex

Are men covered more often in business news than women? To answer the question and questions like these using text corpora, we need a way to infer gender based on the (first) name. In the US, one can easily infer the gender based on the first name using the data made available by the SSA and the Census. No such comparable data, however, exists for many other countries (and languages). 

With that a few caveats and notes:   
1. The gender distribution of a name changes over time, and by country.   
2. Some information about the gender associated with a name in countries (languages) where we don't have data may be recovered from SSA and Census data in US, and similar such data from other countries by exploiting the fact that these countries attract immigrants from various countries. For instance, one can infer gender of the name 'Gaurav' via [https://api.genderize.io/?name=gaurav](https://api.genderize.io/?name=gaurav).   
3. Other ways of getting gender of a name: see [clarifai gender](https://github.com/soodoku/clarifai_gender) that pairs Google Image search with AI to provide gender of a name. 

### Installation

To get the current development version from GitHub:

```r
# install.packages("devtools")
devtools::install_github("appeler/namesex")
```

### License

Scripts are released under the [MIT License](https://opensource.org/licenses/MIT).

<!-- adjacent:start -->

## 🔗 Adjacent Repositories

- [appeler/graphic_names](https://github.com/appeler/graphic_names) — Infer the gender of person with a particular first name using Google image search and Clarifai
- [appeler/public_employee_diversity](https://github.com/appeler/public_employee_diversity) — Imputing the race of public employees using ethnicolr
- [appeler/ethnicolor](https://github.com/appeler/ethnicolor) — Race and Ethnicity based on name using data from census, voter reg. files, etc.
- [appeler/namesexdata](https://github.com/appeler/namesexdata) — Data on international first names and sex of people with that name
- [appeler/naamkaran](https://github.com/appeler/naamkaran) — generative model for names

_Powered by [Adjacent](https://github.com/gojiplus/adjacent)_

<!-- adjacent:end -->
