-- oink.industries
-- lua source: lua/zarev/vp/za0398/ew0398_bullet__wind.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[28] = r5
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r9 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[22] = r10
			else
				K[22] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[13] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[12] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[28] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[23] = r2
			if (not r12) then
				K[23] = 0
			end
			if (not r12) then
				K[12] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[19] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[29] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[27] = r2
			else
				K[27] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[19] = r2
			end
			if (not r9) then
				K[29] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = (r4 * 2.0)
			r13 = floor(r2)
			r2 = A.RandomAttr[3]
			r12 = (r13 < 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = (r9 * 2.0)
			r8 = (r13 > 0.0)
			r13 = (r8 and 1.0 or 0.0)
			r8 = floor(r12)
			r12 = (0.0 - r11)
			r11 = (r12 + r13)
			r13 = (r3 + (-0.10000000149011612))
			r12 = (r3 + (-0.20000000298023224))
			r5 = (r2 * 2.0)
			r10 = fma(14.750000419095169, r13, 0.33000001311302185)
			r7 = floor(r5)
			r5 = fma(14.750000419095169, r13, 0.33000001311302185)
			r6 = fma(14.750000419095169, r13, 0.33000001311302185)
			r13 = (r3 + (-0.70999997854232788))
			r15 = (r3 + (-0.31000000238418579))
			r16 = (r3 + (-0.4699999988079071))
			r17 = (r8 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(1.5454552474100764, r12, 1.1499999761581421)
			r19 = (r8 > 0.0)
			r8 = (r19 and 1.0 or 0.0)
			r19 = fma(0.17241361591961843, r13, 1.4900000095367432)
			r20 = fma(0.17241361591961843, r13, 1.4900000095367432)
			r21 = fma(0.17241361591961843, r13, 1.4900000095367432)
			r13 = fma(1.5454552474100764, r12, 1.1499999761581421)
			r22 = fma(1.5454552474100764, r12, 1.1499999761581421)
			r12 = fma(0.68749935971571574, r15, 1.3200000524520874)
			r23 = fma(0.68749935971571574, r15, 1.3200000524520874)
			r24 = fma(0.68749935971571574, r15, 1.3200000524520874)
			r15 = fma(r16, 0.25000027939679598, 1.4299999475479126)
			r25 = fma(r16, 0.25000027939679598, 1.4299999475479126)
			r26 = fma(r16, 0.25000027939679598, 1.4299999475479126)
			r16 = (0.0 - r18)
			r18 = (r16 + r8)
			r16 = (r4 + r9)
			r8 = (r9 + r2)
			r27 = (r4 + r2)
			r28 = (r3 + (-0.070000000298023224))
			r29 = fma(r16, 0.5, (-0.5))
			r16 = fma(r8, 0.5, (-0.5))
			r8 = fma(r27, 0.5, (-0.5))
			r27 = fma(r28, 11, 0)
			r30 = fma(r28, 11, 0)
			r31 = fma(r28, 11, 0)
			r28 = (r3 + (-0.14000000059604645))
			r32 = (r7 < 0.0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (r29 * 0)
			r29 = (r7 > 0.0)
			r7 = (r29 and 1.0 or 0.0)
			r29 = (r16 * 0.034906584769487381)
			r16 = (r8 * 0)
			r8 = (r1 * (-0.043943305035189187))
			r34 = fma(3.8333325054910778, r28, 0.92000001668930054)
			r35 = fma(3.8333325054910778, r28, 0.92000001668930054)
			r36 = fma(3.8333325054910778, r28, 0.92000001668930054)
			r28 = (0.0 - r33)
			r33 = (r28 + r7)
			r7 = fma(r32, 2.0, 0)
			r32 = fma(r29, 2.0, (-0.052359879016876221))
			r29 = fma(r16, 2.0, 0)
			r16 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = (r3 >= 0.070000000298023224)
			r39 = (r38 and 1.0 or 0.0)
			r38 = exp2(r8)
			r8 = (r18 * 0)
			r18 = (r3 >= 0.10000000149011612)
			r40 = (r18 and 1.0 or 0.0)
			r18 = fma(r39, 0, 0)
			r41 = fma(r39, 0, 0)
			r42 = fma(r39, 0, 0)
			r43 = (0.0 - r40)
			r44 = fma(r39, r43, r39)
			r43 = (r3 >= 0.14000000059604645)
			r39 = (r43 and 1.0 or 0.0)
			r43 = fma(r38, (-33.33336512250753), 33.33336512250753)
			r38 = fma(r27, r44, r18)
			r18 = (0.0 - r39)
			r27 = fma(r40, r18, r40)
			r40 = fma(r30, r44, r41)
			r41 = (r3 >= 0.20000000298023224)
			r30 = (r41 and 1.0 or 0.0)
			r41 = fma(r31, r44, r42)
			r42 = (r33 * 0)
			r33 = (r11 * 0)
			r11 = (r7 * r8)
			r44 = fma(r5, r27, r40)
			r5 = (0.0 - r30)
			r40 = fma(r39, r5, r39)
			r39 = (r8 * r16)
			r8 = (r3 >= 0.31000000238418579)
			r5 = (r8 and 1.0 or 0.0)
			r8 = fma(r6, r27, r41)
			r41 = fma(r10, r27, r38)
			r10 = fma(r35, r40, r44)
			r44 = (r32 * r42)
			r35 = fma(r39, (-2.0), r16)
			r16 = (0.0 - r5)
			r39 = fma(r30, r16, r30)
			r30 = fma(r36, r40, r8)
			r36 = (r3 >= 0.4699999988079071)
			r8 = (r36 and 1.0 or 0.0)
			r36 = (r29 * r33)
			r16 = fma(r34, r40, r41)
			r41 = (r33 * r37)
			r33 = fma(r11, (-2.0), r7)
			r11 = fma(r44, (-2.0), r32)
			r44 = fma(r13, r39, r10)
			r10 = (0.0 - r8)
			r13 = fma(r5, r10, r5)
			r5 = (r3 >= 0.70999997854232788)
			r10 = (r5 and 1.0 or 0.0)
			r5 = (r42 * r28)
			r42 = fma(r41, (-2.0), r37)
			r37 = fma(r17, r39, r16)
			r17 = A.ScaleAttr[2]
			r16 = (r2 + (-0.5))
			r2 = fma(r22, r39, r30)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r23, r13, r44)
			r23 = (0.0 - r10)
			r44 = fma(r8, r23, r8)
			r23 = fma(r5, (-2.0), r28)
			r28 = (r4 + (-0.5))
			r4 = fma(r16, 0, r42)
			r42 = fma(r12, r13, r37)
			r12 = fma(r24, r13, r2)
			r24 = fma(r25, r44, r22)
			r25 = (0.0 - r3)
			r22 = fma(r10, r25, r10)
			r25 = fma(r28, 0, r35)
			r35 = fma(r15, r44, r42)
			r15 = fma(r26, r44, r12)
			r44 = A.ScaleAttr[4]
			r26 = (r9 + (-0.5))
			r9 = fma(r20, r22, r24)
			r24 = fma(r33, r43, r25)
			r25 = A.ScaleAttr[3]
			r33 = fma(r19, r22, r35)
			r35 = fma(r21, r22, r15)
			r22 = fma(r26, 6.2831854820251465, r23)
			r26 = fma(r3, 1.5399999618530273, r9)
			r9 = fma(r36, (-2.0), r29)
			r29 = (r1 + D[2][4])
			r1 = fma(r3, 1.5399999618530273, r33)
			r33 = fma(r3, 1.5399999618530273, r35)
			r35 = fma(r11, r43, r22)
			r22 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r36 = (r26 * r17)
			r26 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r15 = fma(r9, r43, r4)
			r9 = (r14 * r1)
			r1 = cos(r24)
			r14 = sin(r24)
			r24 = sin(r15)
			K[16] = (r36 * D[3][3])
			r36 = cos(r15)
			r15 = cos(r35)
			r4 = (r33 * r25)
			r33 = sin(r35)
			K[26] = (r9 * D[3][2])
			r9 = ((-0.32192807338953117) * r29)
			r35 = exp2(r9)
			r9 = fma((-4.4814203520994171), r35, 4.4814203520994171)
			r35 = (0.0 - r9)
			r9 = (r35 + r29)
			r35 = (r9 * 5.0000002980232416)
			r9 = (r35 * 0)
			r35 = (r9 * 0)
			r25 = (r9 * (-1))
			r43 = (r9 * 0)
			r9 = ((-0.32192807338953117) * r29)
			r29 = exp2(r9)
			r9 = fma(r29, (-5.0000002980232416), 5.0000002980232416)
			r29 = fma(r9, r22, r35)
			K[9] = (r4 * D[3][4])
			K[8] = (r36 * r15)
			K[10] = (0.0 - r24)
			r4 = (r1 * r15)
			r35 = (r14 * r33)
			K[11] = (r36 * r1)
			r22 = (r1 * r33)
			r1 = (r14 * r15)
			K[14] = fma(r24, r4, r35)
			K[15] = (r36 * r33)
			K[17] = (r36 * r14)
			r36 = fma(r9, r11, r25)
			r11 = fma(r9, r3, r43)
			r3 = (0.0 - r1)
			K[21] = fma(r24, r22, r3)
			r3 = fma(r29, r44, r26)
			r29 = (0.0 - r22)
			K[24] = fma(r24, r1, r29)
			r1 = fma(r11, r44, r23)
			K[7] = fma(r24, r35, r4)
			r24 = fma(r36, r44, r17)
			r17 = (r3 * D[4][1])
			r44 = (r3 * D[6][1])
			r36 = (r3 * D[5][1])
			r3 = fma(r24, D[4][2], r17)
			r17 = fma(r24, D[5][2], r36)
			r36 = fma(r1, D[4][3], r3)
			r3 = fma(r24, D[6][2], r44)
			r24 = fma(r1, D[5][3], r17)
			K[25] = (r36 + D[4][4])
			K[20] = (r24 + D[5][4])
			r24 = fma(r1, D[6][3], r3)
			K[18] = (r24 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r8)
			r8 = (K[26] * r6)
			r6 = (r5 * K[10])
			r9 = (K[9] * r7)
			r7 = fma(r8, K[8], r6)
			r6 = (r5 * K[11])
			r10 = fma(r8, K[14], r6)
			r6 = fma(K[15], r9, r7)
			r7 = (r5 * K[17])
			r11 = fma(K[21], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[24], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[22])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[7], r9, r5)
			r5 = (r10 * K[30])
			r8 = fma(r7, K[13], r11)
			r11 = fma(0.0, r9, r12)
			r9 = (0.0 + r6)
			r6 = fma(r7, K[12], r5)
			r5 = (r11 + 1.0)
			r11 = fma(r9, K[29], r8)
			r8 = (r10 * K[28])
			r10 = fma(r9, K[27], r6)
			r6 = fma(K[25], r5, r11)
			r11 = fma(r7, K[23], r8)
			r8 = fma(K[20], r5, r10)
			r10 = (r6 * W[11][1])
			r7 = (r6 * W[10][1])
			r12 = (r6 * W[9][1])
			r13 = fma(r9, K[19], r11)
			r9 = (r6 * W[8][1])
			r6 = fma(r8, W[11][2], r10)
			r10 = fma(r8, W[10][2], r7)
			r7 = fma(r8, W[9][2], r12)
			r12 = fma(K[18], r5, r13)
			r5 = fma(r8, W[8][2], r9)
			r9 = fma(r12, W[11][3], r6)
			r6 = fma(r12, W[10][3], r10)
			r10 = fma(r12, W[9][3], r7)
			r7 = fma(r12, W[8][3], r5)
			r12 = (r9 + W[11][4])
			r9 = (r6 + W[10][4])
			r6 = (r10 + W[9][4])
			r10 = (r7 + W[8][4])
			r2 = r10
			r4 = r6
			r1 = r9
			r3 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

