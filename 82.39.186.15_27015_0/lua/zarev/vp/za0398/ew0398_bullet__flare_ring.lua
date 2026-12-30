-- oink.industries
-- lua source: lua/zarev/vp/za0398/ew0398_bullet__flare_ring.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45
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
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[8] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r11) then
				r5 = 0
			end
			K[30] = r5
			if (not r12) then
				r2 = 0
			end
			K[25] = r2
			if r9 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = r10
			if r11 then
				r10 = (r13 * D[8][1])
				K[30] = r10
			end
			if r11 then
				r10 = (r13 * D[9][1])
				K[17] = r10
			else
				K[17] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r6 = r10
			else
				r6 = 0
			end
			K[29] = r6
			if r12 then
				r6 = (r2 * D[9][2])
				r10 = r6
			else
				r10 = 0
			end
			r6 = (r8 + r7)
			K[19] = r10
			if r11 then
				r11 = (r13 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[25] = r11
			end
			if (not r12) then
				K[19] = 0
			end
			if (not r12) then
				K[29] = 0
			end
			if (not r9) then
				r5 = 0
			end
			K[22] = r5
			if r9 then
				r12 = (r5 * D[8][3])
				K[12] = r12
			else
				K[12] = 0
			end
			if r9 then
				r12 = (r5 * D[9][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r9 then
				r9 = (r5 * D[10][3])
				K[22] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r5 = A.RandomAttr[3]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r11 < 0.0)
			r2 = (r12 and 1.0 or 0.0)
			r12 = (r9 * 2.0)
			r13 = (r11 > 0.0)
			r11 = (r13 and 1.0 or 0.0)
			r13 = floor(r12)
			r12 = (r3 + 0)
			r10 = (0.0 - r2)
			r2 = (r10 + r11)
			r11 = (r3 + (-0.079999998211860657))
			r10 = (r5 * 2.0)
			r7 = fma(4.6666669978035689, r11, 0.63999998569488525)
			r8 = floor(r10)
			r10 = fma(4.6666669978035689, r11, 0.63999998569488525)
			r14 = fma(4.6666669978035689, r11, 0.63999998569488525)
			r11 = (r3 + (-0.70999997854232788))
			r15 = fma(r12, 5.6249999767169356, 0.18999999761581421)
			r16 = fma(r12, 5.6249999767169356, 0.18999999761581421)
			r17 = fma(r12, 5.6249999767169356, 0.18999999761581421)
			r12 = (r3 + (-0.14000000059604645))
			r18 = (r3 + (-0.31000000238418579))
			r19 = (r3 + (-0.4699999988079071))
			r20 = (r13 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(0.17241361591961843, r11, 1.4900000095367432)
			r22 = (r13 > 0.0)
			r13 = (r22 and 1.0 or 0.0)
			r22 = fma(0.17241361591961843, r11, 1.4900000095367432)
			r23 = fma(0.17241361591961843, r11, 1.4900000095367432)
			r11 = fma(3.8333325054910778, r12, 0.92000001668930054)
			r24 = fma(3.8333325054910778, r12, 0.92000001668930054)
			r25 = fma(3.8333325054910778, r12, 0.92000001668930054)
			r12 = fma(0.68749935971571574, r18, 1.3200000524520874)
			r26 = fma(0.68749935971571574, r18, 1.3200000524520874)
			r27 = fma(0.68749935971571574, r18, 1.3200000524520874)
			r18 = fma(r19, 0.25000027939679598, 1.4299999475479126)
			r28 = fma(r19, 0.25000027939679598, 1.4299999475479126)
			r29 = fma(r19, 0.25000027939679598, 1.4299999475479126)
			r19 = (0.0 - r21)
			r21 = (r19 + r13)
			r13 = (r4 + r9)
			r19 = (r9 + r5)
			r30 = (r4 + r5)
			r31 = (r3 + (-0.20000000298023224))
			r32 = fma(r13, 0.5, (-0.5))
			r13 = fma(r19, 0.5, (-0.5))
			r19 = fma(r30, 0.5, (-0.5))
			r30 = (r8 < 0.0)
			r33 = (r30 and 1.0 or 0.0)
			r30 = fma(1.5454552474100764, r31, 1.1499999761581421)
			r34 = (r8 > 0.0)
			r8 = (r34 and 1.0 or 0.0)
			r34 = fma(1.5454552474100764, r31, 1.1499999761581421)
			r35 = fma(1.5454552474100764, r31, 1.1499999761581421)
			r31 = (r32 * 0)
			r32 = (r13 * 0)
			r13 = (r19 * 0)
			r19 = (0.0 - r33)
			r33 = (r19 + r8)
			r8 = fma(r31, 2.0, 0)
			r31 = fma(r32, 2.0, 0)
			r32 = fma(r13, 2.0, 0)
			r13 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r37 = (r3 >= 0)
			r38 = (r37 and 1.0 or 0.0)
			r37 = (r3 >= 0.079999998211860657)
			r39 = (r37 and 1.0 or 0.0)
			r37 = (r21 * 0)
			r21 = (r3 >= 0.14000000059604645)
			r40 = (r21 and 1.0 or 0.0)
			r21 = (r33 * 0)
			r33 = fma(r38, (-0.18999999761581421), 0.18999999761581421)
			r41 = fma(r38, (-0.18999999761581421), 0.18999999761581421)
			r42 = fma(r38, (-0.18999999761581421), 0.18999999761581421)
			r43 = (0.0 - r39)
			r44 = fma(r38, r43, r38)
			r43 = (0.0 - r40)
			r38 = fma(r39, r43, r39)
			r39 = (r2 * 0)
			r2 = (r3 >= 0.20000000298023224)
			r43 = (r2 and 1.0 or 0.0)
			r2 = (r3 >= 0.31000000238418579)
			r45 = (r2 and 1.0 or 0.0)
			r2 = fma(r15, r44, r33)
			r33 = fma(r16, r44, r41)
			r41 = fma(r17, r44, r42)
			r42 = (0.0 - r43)
			r44 = fma(r40, r42, r40)
			r42 = (r8 * r37)
			r40 = fma(r7, r38, r2)
			r7 = fma(r10, r38, r33)
			r10 = (r37 * r13)
			r37 = fma(r14, r38, r41)
			r38 = fma(r11, r44, r40)
			r40 = fma(r24, r44, r7)
			r24 = (r31 * r21)
			r7 = fma(r42, (-2.0), r8)
			r42 = fma(r10, (-2.0), r13)
			r10 = (0.0 - r45)
			r13 = fma(r43, r10, r43)
			r43 = fma(r25, r44, r37)
			r37 = (r3 >= 0.4699999988079071)
			r25 = (r37 and 1.0 or 0.0)
			r37 = (r32 * r39)
			r44 = (r39 * r36)
			r39 = fma(r24, (-2.0), r31)
			r31 = fma(r34, r13, r40)
			r40 = fma(r30, r13, r38)
			r38 = A.ScaleAttr[2]
			r30 = (0.0 - r25)
			r34 = fma(r45, r30, r45)
			r45 = fma(r35, r13, r43)
			r35 = (r3 >= 0.70999997854232788)
			r13 = (r35 and 1.0 or 0.0)
			r35 = fma(r44, (-2.0), r36)
			r36 = (r5 + (-0.5))
			r5 = fma(r37, (-2.0), r32)
			r32 = (r3 >= 1)
			r3 = (r32 and 1.0 or 0.0)
			r32 = fma(r26, r34, r31)
			r31 = (0.0 - r13)
			r26 = fma(r25, r31, r25)
			r31 = (r4 + (-0.5))
			r4 = fma(r36, 0, r35)
			r35 = fma(r12, r34, r40)
			r12 = fma(r27, r34, r45)
			r45 = (r21 * r19)
			r21 = fma(r28, r26, r32)
			r28 = (0.0 - r3)
			r32 = fma(r13, r28, r13)
			r13 = fma(r31, 0, r42)
			r31 = fma(r18, r26, r35)
			r18 = fma(r29, r26, r12)
			r29 = A.ScaleAttr[4]
			r26 = fma(r45, (-2.0), r19)
			r45 = (r9 + (-0.5))
			r9 = fma(r22, r32, r21)
			r22 = fma(r7, r1, r13)
			r13 = A.ScaleAttr[3]
			r7 = fma(r20, r32, r31)
			r31 = fma(r23, r32, r18)
			r23 = fma(r45, 0, r26)
			r45 = fma(r3, 1.5399999618530273, r9)
			r9 = (r1 + D[2][4])
			r26 = fma(r5, r1, r4)
			r5 = fma(r3, 1.5399999618530273, r7)
			r7 = fma(r3, 1.5399999618530273, r31)
			r31 = fma(r39, r1, r23)
			r23 = A.LocalVecAttr[1]
			r39 = A.LocalVecAttr[2]
			r1 = A.LocalVecAttr[3]
			r3 = (r45 * r38)
			r38 = A.LocalPosAttr[1]
			r45 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r32 = (r9 * r9)
			r18 = sin(r26)
			r20 = cos(r26)
			K[28] = (r3 * D[3][3])
			r3 = cos(r22)
			r26 = (r32 * 0)
			r32 = sin(r22)
			r22 = (r6 * r5)
			r5 = cos(r31)
			r6 = sin(r31)
			r31 = (r7 * r13)
			r7 = (r26 * 0.5)
			r13 = (r7 * (-1))
			r7 = (r26 * 0.5)
			r21 = (r7 * 0)
			K[26] = (r22 * D[3][2])
			r22 = (r26 * 0.5)
			r26 = (r22 * 0)
			r22 = fma(r9, r23, r26)
			K[10] = (r31 * D[3][4])
			K[9] = (r20 * r5)
			K[11] = (0.0 - r18)
			r31 = (r3 * r5)
			r23 = (r32 * r6)
			K[13] = (r20 * r3)
			r26 = (r3 * r6)
			r3 = (r32 * r5)
			K[15] = fma(r18, r31, r23)
			K[16] = (r20 * r6)
			K[18] = (r20 * r32)
			r32 = fma(r9, r39, r13)
			r13 = fma(r9, r1, r21)
			r21 = (0.0 - r3)
			K[21] = fma(r18, r26, r21)
			r21 = fma(r22, r29, r38)
			r38 = (0.0 - r26)
			K[24] = fma(r18, r3, r38)
			r38 = fma(r13, r29, r4)
			K[7] = fma(r18, r23, r31)
			r18 = fma(r32, r29, r45)
			r29 = (r21 * D[4][1])
			r45 = (r21 * D[6][1])
			r32 = (r21 * D[5][1])
			r21 = fma(r18, D[4][2], r29)
			r29 = fma(r18, D[5][2], r32)
			r32 = fma(r38, D[4][3], r21)
			r21 = fma(r38, D[5][3], r29)
			K[23] = (r32 + D[4][4])
			r32 = fma(r18, D[6][2], r45)
			K[14] = (r21 + D[5][4])
			r21 = fma(r38, D[6][3], r32)
			K[20] = (r21 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r5 = (K[28] * r8)
			r8 = (K[26] * r6)
			r6 = (r5 * K[11])
			r9 = (K[10] * r7)
			r7 = fma(r8, K[9], r6)
			r6 = (r5 * K[13])
			r10 = fma(r8, K[15], r6)
			r6 = fma(K[16], r9, r7)
			r7 = (r5 * K[18])
			r11 = fma(K[21], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[24], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[30])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[7], r9, r5)
			r5 = (r10 * K[17])
			r8 = fma(r7, K[29], r11)
			r11 = fma(0.0, r9, r12)
			r9 = (0.0 + r6)
			r6 = fma(r7, K[19], r5)
			r5 = (r10 * K[8])
			r10 = (r11 + 1.0)
			r11 = fma(r9, K[12], r8)
			r8 = fma(r9, K[27], r6)
			r6 = fma(r7, K[25], r5)
			r5 = fma(K[23], r10, r11)
			r11 = fma(K[14], r10, r8)
			r8 = fma(r9, K[22], r6)
			r9 = (r5 * W[11][1])
			r6 = (r5 * W[10][1])
			r7 = (r5 * W[9][1])
			r12 = (r5 * W[8][1])
			r5 = fma(r11, W[11][2], r9)
			r9 = fma(r11, W[10][2], r6)
			r6 = fma(r11, W[9][2], r7)
			r7 = fma(K[20], r10, r8)
			r10 = fma(r11, W[8][2], r12)
			r11 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[10][3], r9)
			r9 = fma(r7, W[9][3], r6)
			r6 = fma(r7, W[8][3], r10)
			r7 = (r11 + W[11][4])
			r11 = (r5 + W[10][4])
			r5 = (r9 + W[9][4])
			r9 = (r6 + W[8][4])
			r2 = r9
			r4 = r5
			r1 = r11
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

