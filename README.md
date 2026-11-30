# BerberisthunbergiiSDM
This is the repository for Kellen's research regarding the analysis and creation of species distribution models for Berberis thunbergii (Japanese Barberry)
Future changes will occurr here.

Test of md walkthrough

#Title

Description

Here is the following code:

```
JB_Biomod_Eval_Data.A <- BIOMOD_FormatingData(resp.name = "Berberis thunbergii",
                                              resp.var = JB_Biomod_Data.Sorted$Abundance,
                                              resp.xy = JB_Coordinates,
                                              expl.var = JB.expl_raster,
                                              eval.resp.var = JB_Biomod_Data.Sorted$Abundance,
                                              eval.resp.xy = JB_Coordinates,
                                              eval.expl.var = JB.expl_raster,
                                              data.type = 'abundance')
```

*Italics*
**Bold**
<ins>underlined</ins>

> Block Quote?

<sub>subscript</sub>
<sup>superscript</sup>

# A first-level heading
## A second-level heading
### A third-level heading