-- oink.industries
-- lua source: lua/zarev/vp/za0141/ew0141_user__wind01.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 + r5)
			r8 = (r5 + r2)
			r9 = (r4 + r2)
			r10 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = (r4 * 2.0)
			r11 = floor(r9)
			r9 = (r2 * 2.0)
			r12 = floor(r9)
			r9 = (r5 * 2.0)
			r13 = floor(r9)
			r9 = (r11 > 0.0)
			r14 = (r9 and 1.0 or 0.0)
			r9 = (r11 < 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (r3 + 0)
			r15 = (r3 + (-0.23999999463558197))
			r16 = (0.0 - r11)
			r11 = (r14 + r16)
			r16 = (r3 + (-0.62000000476837158))
			r14 = (r13 > 0.0)
			r17 = (r14 and 1.0 or 0.0)
			r14 = fma(r9, 2.9166666821887097, 0.54000002145767212)
			r18 = fma(r9, 2.9166666821887097, 0.54000002145767212)
			r19 = (r13 < 0.0)
			r13 = (r19 and 1.0 or 0.0)
			r19 = fma(r9, 2.9166666821887097, 0.54000002145767212)
			r9 = (r12 > 0.0)
			r20 = (r9 and 1.0 or 0.0)
			r9 = fma(r15, 0.71052624664973862, 1.2400000095367432)
			r21 = (r12 < 0.0)
			r12 = (r21 and 1.0 or 0.0)
			r21 = fma(r15, 0.71052624664973862, 1.2400000095367432)
			r22 = fma(r15, 0.71052624664973862, 1.2400000095367432)
			r15 = fma(r16, 0.23684219607355969, 1.5099999904632568)
			r23 = fma(r16, 0.23684219607355969, 1.5099999904632568)
			r24 = (0.0 - r13)
			r13 = (r17 + r24)
			r17 = (r1 * (-0.036525840746621956))
			r24 = fma(r16, 0.23684219607355969, 1.5099999904632568)
			r16 = (0.0 - r12)
			r12 = (r20 + r16)
			r20 = (r3 >= 0)
			r16 = (r20 and 1.0 or 0.0)
			r20 = (r3 >= 0.23999999463558197)
			r25 = (r20 and 1.0 or 0.0)
			r20 = exp2(r17)
			r17 = fma(r16, (-0.54000002145767212), 0.54000002145767212)
			r26 = (0.0 - r16)
			r27 = fma(r25, r26, r16)
			r26 = fma(r16, (-0.54000002145767212), 0.54000002145767212)
			r28 = fma(r16, (-0.54000002145767212), 0.54000002145767212)
			r16 = (r3 >= 0.62000000476837158)
			r29 = (r16 and 1.0 or 0.0)
			r16 = (r10 * 0)
			r10 = (r7 * 0)
			r7 = (r8 * 0)
			r8 = fma(r14, r27, r17)
			r14 = fma(r18, r27, r26)
			r18 = fma(r19, r27, r28)
			r27 = (0.0 - r29)
			r19 = fma(r25, r27, r25)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = fma(r16, 2.0, 0)
			r16 = fma(r10, 2.0, 0.0087266461923718452)
			r10 = fma(r7, 2.0, 0)
			r7 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r26 = fma(r20, (-40.000038147009036), 40.000038147009036)
			r20 = fma(r9, r19, r8)
			r9 = (0.0 - r3)
			r8 = fma(r29, r9, r29)
			r9 = (r11 * 1)
			r11 = A.ScaleAttr[2]
			r29 = (r12 * 1)
			r12 = A.ScaleAttr[3]
			r17 = fma(r8, r15, r20)
			r20 = (r1 + D[2][4])
			r1 = fma(r22, r19, r18)
			r22 = (r13 * 1)
			r13 = fma(r21, r19, r14)
			r19 = (r16 * r29)
			r21 = (r2 + (-0.5))
			r2 = (r20 * r20)
			r14 = fma(r8, r24, r1)
			r1 = (r10 * r9)
			r24 = (r25 * r22)
			r18 = fma(r19, (-2.0), r16)
			r16 = fma(r8, r23, r13)
			r13 = (r2 * 0)
			r2 = (r22 * r7)
			r22 = (r9 * r28)
			r9 = (r29 * r27)
			r29 = fma(r1, (-2.0), r10)
			r10 = fma(r24, (-2.0), r25)
			r25 = (r13 * 0.5)
			r24 = (r25 * 0)
			r25 = (r13 * 0.5)
			r1 = (r25 * (-1))
			r25 = fma(r2, (-2.0), r7)
			r2 = fma(r22, (-2.0), r28)
			r22 = fma(r9, (-2.0), r27)
			r27 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = (r13 * 0.5)
			r13 = (r5 * 0)
			r5 = fma(r21, 0, r2)
			r2 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r28 = fma(r27, 0, r25)
			r27 = A.ScaleAttr[4]
			r25 = fma(r4, 6.2831854820251465, r22)
			r4 = fma(r3, 1.6000000238418579, r17)
			r17 = fma(r3, 1.6000000238418579, r16)
			r16 = fma(r29, r26, r5)
			r5 = fma(r3, 1.6000000238418579, r14)
			r14 = fma(r10, r26, r28)
			r28 = fma(r18, r26, r25)
			r18 = (r6 * r4)
			r6 = (r17 * r11)
			r11 = (r5 * r12)
			r5 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r4 = cos(r16)
			r25 = sin(r14)
			K[20] = (r18 * D[3][2])
			r18 = cos(r14)
			K[11] = (r6 * D[3][3])
			r6 = cos(r28)
			K[9] = (r11 * D[3][4])
			r11 = sin(r28)
			r28 = sin(r16)
			r16 = fma(r20, r2, r24)
			r24 = fma(r20, r21, r1)
			r1 = fma(r20, r9, r13)
			K[13] = (r4 * r25)
			K[14] = (r4 * r18)
			r9 = (r25 * r6)
			r13 = (r18 * r6)
			K[21] = (r4 * r6)
			r6 = (r25 * r11)
			K[8] = (0.0 - r28)
			r25 = (r18 * r11)
			K[7] = (r4 * r11)
			K[17] = fma(r28, r13, r6)
			r4 = (0.0 - r25)
			K[16] = fma(r28, r9, r4)
			r4 = fma(r16, r27, r5)
			r16 = (0.0 - r9)
			K[19] = fma(r28, r25, r16)
			K[12] = fma(r28, r6, r13)
			r13 = fma(r24, r27, r12)
			r24 = (r4 * D[4][1])
			r12 = (r4 * D[5][1])
			r6 = fma(r1, r27, r17)
			r17 = fma(r13, D[4][2], r24)
			r24 = fma(r13, D[5][2], r12)
			r12 = (r4 * D[6][1])
			r4 = fma(r6, D[4][3], r17)
			r17 = fma(r6, D[5][3], r24)
			r24 = fma(r13, D[6][2], r12)
			K[18] = (r4 + D[4][4])
			K[15] = (r17 + D[5][4])
			r17 = fma(r6, D[6][3], r24)
			K[10] = (r17 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[20] * r8)
			r8 = (K[11] * r5)
			r5 = (K[9] * r7)
			r7 = (r8 * K[8])
			r9 = (r8 * K[14])
			r10 = (r8 * K[13])
			r8 = fma(r6, K[21], r7)
			r7 = fma(r6, K[17], r9)
			r9 = fma(K[7], r5, r8)
			r8 = fma(r6, K[16], r10)
			r6 = fma(K[19], r5, r7)
			r7 = (r9 * W[12][1])
			r10 = fma(K[12], r5, r8)
			r5 = (r9 * W[13][1])
			r8 = (r9 * W[14][1])
			r9 = fma(r6, W[12][2], r7)
			r7 = fma(r6, W[13][2], r5)
			r5 = fma(r6, W[14][2], r8)
			r6 = fma(r10, W[12][3], r9)
			r9 = fma(r10, W[13][3], r7)
			r7 = fma(r10, W[14][3], r5)
			r10 = (r6 + W[12][4])
			r6 = (r9 + W[13][4])
			r9 = (r7 + W[14][4])
			r7 = (K[18] + r10)
			r10 = (K[15] + r6)
			r6 = (r7 * W[0][1])
			r5 = (r7 * W[1][1])
			r8 = (K[10] + r9)
			r9 = (r7 * W[2][1])
			r11 = (r7 * W[9][1])
			r12 = fma(r10, W[0][2], r6)
			r6 = fma(r10, W[1][2], r5)
			r5 = (r7 * W[3][1])
			r13 = fma(r10, W[2][2], r9)
			r9 = fma(r8, W[0][3], r12)
			r12 = fma(r8, W[1][3], r6)
			r6 = fma(r10, W[3][2], r5)
			r5 = fma(r8, W[2][3], r13)
			r13 = (r9 + W[0][4])
			r9 = (r12 + W[1][4])
			r12 = fma(r8, W[3][3], r6)
			r6 = (r5 + W[2][4])
			r5 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + W[3][4])
			r12 = (r6 + 0)
			r6 = fma(r9, W[7][2], r5)
			r5 = fma(r9, W[6][2], r14)
			r14 = (r7 * W[11][1])
			r9 = (r7 * W[8][1])
			r7 = fma(r12, W[7][3], r6)
			r6 = fma(r12, W[6][3], r5)
			r12 = fma(r10, W[11][2], r14)
			r14 = fma(r10, W[9][2], r11)
			r11 = fma(r10, W[8][2], r9)
			r10 = fma(r13, W[7][4], r7)
			r7 = fma(r13, W[6][4], r6)
			r6 = (1.0 / r10)
			r10 = fma(r8, W[11][3], r12)
			r12 = fma(r8, W[9][3], r14)
			r14 = fma(r8, W[8][3], r11)
			r8 = (r10 + W[11][4])
			r10 = (r12 + W[9][4])
			r12 = (r14 + W[8][4])
			r14 = (r7 * r6)
			r7 = (r14 * r8)
			r2 = r12
			r4 = r10
			r1 = r7
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

