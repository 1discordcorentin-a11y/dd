-- oink.industries
-- lua source: lua/zarev/vp/za0523/ew0523_bullet__ground_b.lua
local H = ...
local abs = H.abs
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43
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
			r2 = (r1 + 0)
			r5 = (r1 + 0)
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[9][2], D[9][2], r6)
			r6 = (r4 * 0)
			r8 = (r4 * 0)
			r9 = mn(0.0, r4)
			r10 = fma(0.050000000000000003, r2, r6)
			r6 = (D[8][1] * D[8][1])
			r2 = fma(r5, 0.02, r8)
			r5 = (r9 + (-0.0))
			r9 = clamp(r5, 0.0, 1.0)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = (r2 * 6.28318548)
			r8 = fma(D[8][3], D[8][3], r5)
			r5 = (D[10][1] * D[10][1])
			r11 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r8)
			r12 = cos(r6)
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = (r10 * 6.28318548)
			r13 = floor(r10)
			r14 = floor(r2)
			r15 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r11)
			r16 = (r7 > 0.0)
			r7 = sqrt(r15)
			r17 = fma(r12, 0.5, 0.5)
			r12 = cos(r5)
			r5 = A.ScaleAttr[1]
			r18 = (0.0 - r13)
			r13 = (r10 + r18)
			r10 = (0.0 - r14)
			r14 = (r2 + r10)
			r10 = r8
			r2 = r11
			r18 = r15
			if r16 then
				r19 = rsq(r8)
				r10 = r19
			end
			r19 = (r6 > 0.0)
			r6 = fma(r12, 0.5, 0.5)
			r12 = (r7 > 0.0)
			r7 = (r13 >= 0.5)
			r8 = (r7 and 1.0 or 0.0)
			r7 = fma(r13, 0, 1.0)
			if r19 then
				r13 = rsq(r11)
				r2 = r13
			end
			r13 = (r14 >= 0.5)
			r11 = (r13 and 1.0 or 0.0)
			if r12 then
				r13 = rsq(r15)
				r18 = r13
			end
			r13 = fma(r6, 0, 1.0)
			r6 = fma(r17, (-0.019999999552965164), 1.0)
			r17 = fma(r14, (-0.019999999552965164), 1.0)
			r14 = fma(r8, 0, 0)
			r8 = abs(r7)
			r7 = (r8 + (-0.0))
			r8 = fma(r11, (-0.019999999552965164), 0.019999999552965164)
			r11 = (r13 * 1)
			r13 = (1 * r6)
			r6 = abs(r17)
			r17 = (r6 + (-0.0))
			r6 = (0.0 - r14)
			r14 = (r6 + 1.0)
			r6 = (r9 + r5)
			r9 = (0.0 - r8)
			r8 = (r9 + 1.0)
			r9 = fma(0, r7, r11)
			r11 = r13
			if r16 then
				r7 = (r10 * D[8][1])
				r5 = r7
			else
				r5 = 1
			end
			r7 = fma(0, r17, r13)
			r13 = abs(r14)
			r14 = (r13 + (-0.0))
			K[8] = r5
			if r16 then
				r5 = (r10 * D[9][1])
				r11 = r5
			end
			r5 = abs(r8)
			r8 = (r5 + (-0.0))
			K[15] = r11
			if r16 then
				r11 = (r10 * D[10][1])
				r10 = r11
			else
				r10 = 1
			end
			K[22] = r10
			if r19 then
				r10 = (r2 * D[8][2])
				r11 = r10
			else
				r11 = 0
			end
			K[16] = r11
			if r19 then
				r11 = (r2 * D[9][2])
				r10 = r11
			else
				r10 = 0.019999999552965164
			end
			r11 = fma(0, r14, r9)
			K[9] = r10
			if r19 then
				r10 = (r2 * D[10][2])
				r2 = r10
			else
				r2 = 0
			end
			r10 = fma(0, r8, r7)
			K[20] = r2
			if r12 then
				r2 = (r18 * D[8][3])
				r7 = r2
			else
				r7 = 0
			end
			K[12] = r7
			if r12 then
				r7 = (r18 * D[9][3])
				r2 = r7
			else
				r2 = 0
			end
			K[10] = r2
			if r12 then
				r2 = (r18 * D[10][3])
				r18 = r2
			else
				r18 = 0
			end
			K[7] = r18
			if (not r16) then
				K[22] = 0
			end
			if (not r16) then
				K[15] = 0
			end
			if (not r16) then
				K[8] = 0
			end
			if (not r19) then
				K[20] = 0
			end
			if (not r19) then
				K[9] = 0
			end
			if (not r19) then
				K[16] = 0
			end
			if (not r12) then
				K[7] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r12) then
				K[12] = 0
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r16 = (r4 + r12)
			r18 = (r12 + r19)
			r2 = (r4 + r19)
			r7 = fma(r16, 0.5, (-0.5))
			r16 = fma(r18, 0.5, (-0.5))
			r18 = fma(r2, 0.5, (-0.5))
			r2 = (r4 * 2.0)
			r8 = floor(r2)
			r2 = (r8 < 0.0)
			r9 = (r2 and 1.0 or 0.0)
			r2 = (r19 * 2.0)
			r14 = (r8 > 0.0)
			r8 = (r14 and 1.0 or 0.0)
			r14 = floor(r2)
			r2 = (r12 * 2.0)
			r5 = floor(r2)
			r2 = (0.0 - r9)
			r9 = (r2 + r8)
			r2 = (r3 + (-0.019999999552965164))
			r8 = (r3 + (-0.12999999523162842))
			r13 = fma(0, r2, 1.3300000429153442)
			r17 = fma(15.000000931322596, r2, 0.70999997854232788)
			r15 = fma(0, r2, 1.3300000429153442)
			r2 = fma(r8, 0, 1.3300000429153442)
			r20 = (r5 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r8, 0, 1.0099999904632568)
			r22 = fma(r8, 0, 1.3300000429153442)
			r8 = (r5 > 0.0)
			r5 = (r8 and 1.0 or 0.0)
			r8 = (r14 < 0.0)
			r23 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.2199999988079071))
			r24 = (r14 > 0.0)
			r14 = (r24 and 1.0 or 0.0)
			r24 = (r3 + 0)
			r25 = (0.0 - r21)
			r21 = (r25 + r5)
			r5 = fma(r8, 0, 1.3300000429153442)
			r25 = fma(r8, 0, 1.0099999904632568)
			r26 = fma(r8, 0, 1.3300000429153442)
			r8 = (0.0 - r23)
			r23 = (r8 + r14)
			r14 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r28 = fma(r24, 0, 1.3300000429153442)
			r29 = fma(r24, 30.000001862645192, 0.31000000238418579)
			r30 = fma(r24, 0, 1.3300000429153442)
			r24 = (r3 + (-0.0099999997764825821))
			r31 = (r3 >= 0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = (r3 + (-0.039999999105930328))
			r33 = (r3 >= 0.0099999997764825821)
			r34 = (r33 and 1.0 or 0.0)
			r33 = fma(0, r24, 1.3300000429153442)
			r35 = fma(9.9999966472386568, r24, 0.61000001430511475)
			r36 = fma(0, r24, 1.3300000429153442)
			r24 = fma(r32, (-1.3300000429153442), 1.3300000429153442)
			r37 = (r3 >= 0.019999999552965164)
			r38 = (r37 and 1.0 or 0.0)
			r37 = fma(r32, (-0.31000000238418579), 0.31000000238418579)
			r39 = fma(r32, (-1.3300000429153442), 1.3300000429153442)
			r40 = (0.0 - r34)
			r41 = fma(r32, r40, r32)
			r40 = fma(0, r31, 1.3300000429153442)
			r32 = fma(0, r31, 1.0099999904632568)
			r42 = fma(0, r31, 1.3300000429153442)
			r31 = (r18 * 0)
			r18 = (r7 * 0)
			r7 = (r16 * 0)
			r16 = (r9 * 1)
			r9 = (0.0 - r38)
			r43 = fma(r34, r9, r34)
			r9 = (r21 * 0)
			r21 = fma(r28, r41, r24)
			r28 = fma(r29, r41, r37)
			r29 = (r3 >= 0.039999999105930328)
			r37 = (r29 and 1.0 or 0.0)
			r29 = (r23 * 0)
			r23 = fma(r30, r41, r39)
			r41 = A.ScaleAttr[4]
			r39 = fma(r31, 2.0, 0)
			r31 = fma(r18, 2.0, 0)
			r18 = fma(r7, 2.0, 0)
			r7 = (r16 * r27)
			r30 = fma(r35, r43, r28)
			r35 = (0.0 - r37)
			r28 = fma(r38, r35, r38)
			r35 = fma(r36, r43, r23)
			r23 = fma(r33, r43, r21)
			r21 = (r39 * r16)
			r16 = fma(r7, (-2.0), r27)
			r27 = (r31 * r9)
			r7 = fma(r17, r28, r30)
			r30 = fma(r15, r28, r35)
			r35 = fma(r13, r28, r23)
			r23 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r15 = fma(r21, (-2.0), r39)
			r39 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r43 = (r1 + D[2][4])
			r33 = fma(r27, (-2.0), r31)
			r31 = (r18 * r29)
			r27 = (r3 >= 0.12999999523162842)
			r36 = (r27 and 1.0 or 0.0)
			r27 = (r29 * r8)
			r29 = (r9 * r14)
			r9 = (r19 + (-0.5))
			r19 = fma(r31, (-2.0), r18)
			r18 = (0.0 - r36)
			r31 = fma(r37, r18, r37)
			r18 = fma(r27, (-2.0), r8)
			r8 = fma(r29, (-2.0), r14)
			r29 = fma(r9, 0, r16)
			r9 = fma(r40, r31, r35)
			r40 = fma(r32, r31, r7)
			r32 = fma(r42, r31, r30)
			r31 = (r3 >= 0.2199999988079071)
			r42 = (r31 and 1.0 or 0.0)
			r31 = (r4 + (-0.5))
			r4 = (r12 + (-0.5))
			r12 = ((-3.3219280733895316) * r43)
			r30 = exp2(r12)
			r12 = fma((-0.43429447842558044), r30, 0.43429447842558044)
			r30 = (0.0 - r12)
			r12 = (r30 + r43)
			r30 = (r12 * 1.1111111129507607)
			r12 = (r30 * 0)
			r30 = (r12 * 0)
			r7 = (r12 * 0)
			r35 = (r12 * 0)
			r12 = ((-3.3219280733895316) * r43)
			r43 = exp2(r12)
			r12 = fma(r43, (-1.1111111129507607), 1.1111111129507607)
			r43 = fma(r4, 6.2831854820251465, r18)
			r4 = (0.0 - r42)
			r18 = fma(r36, r4, r36)
			r4 = fma(r31, 0, r8)
			r31 = A.ScaleAttr[2]
			r8 = fma(r12, r39, r30)
			r39 = A.ScaleAttr[3]
			r30 = (r3 >= 1)
			r3 = (r30 and 1.0 or 0.0)
			r30 = fma(r2, r18, r9)
			r2 = fma(r20, r18, r40)
			r40 = fma(r22, r18, r32)
			r22 = fma(r12, r21, r7)
			r21 = fma(r12, r17, r35)
			r12 = (0.0 - r3)
			r17 = fma(r42, r12, r42)
			r42 = fma(r15, r1, r29)
			r29 = fma(r19, r1, r43)
			r43 = fma(r33, r1, r4)
			r4 = fma(r8, r41, r23)
			r8 = fma(r22, r41, r28)
			r22 = fma(r5, r17, r30)
			r30 = fma(r25, r17, r2)
			r2 = fma(r26, r17, r40)
			r40 = fma(r21, r41, r13)
			r41 = fma(r3, 1.3300000429153442, r22)
			r22 = cos(r42)
			r13 = fma(r3, 1.0099999904632568, r30)
			r30 = fma(r3, 1.3300000429153442, r2)
			r3 = (r4 * D[6][1])
			r2 = cos(r43)
			r21 = (r6 * r41)
			r6 = sin(r43)
			r43 = (r13 * r31)
			r13 = (r30 * r39)
			r39 = (r4 * D[4][1])
			r30 = sin(r29)
			r31 = fma(r8, D[6][2], r3)
			r3 = cos(r29)
			r29 = (r10 * r43)
			r43 = sin(r42)
			r42 = (r11 * r21)
			r21 = (r4 * D[5][1])
			K[17] = (r13 * D[3][4])
			r13 = fma(r8, D[4][2], r39)
			K[18] = (r29 * D[3][3])
			K[19] = (r22 * r6)
			r29 = fma(r8, D[5][2], r21)
			r8 = fma(r40, D[4][3], r13)
			r13 = (r2 * r30)
			K[21] = (r22 * r30)
			r21 = (r30 * r6)
			r30 = (r3 * r6)
			K[23] = (r22 * r2)
			K[25] = (r22 * r3)
			r22 = (r2 * r3)
			K[24] = (r42 * D[3][2])
			r42 = (0.0 - r13)
			K[26] = fma(r43, r30, r42)
			r42 = (0.0 - r30)
			K[27] = fma(r43, r13, r42)
			K[13] = (r8 + D[4][4])
			K[28] = fma(r43, r22, r21)
			K[29] = fma(r43, r21, r22)
			K[30] = (0.0 - r43)
			r43 = fma(r40, D[6][3], r31)
			r31 = fma(r40, D[5][3], r29)
			K[14] = (r31 + D[5][4])
			K[11] = (r43 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.25, r6)
			r6 = (K[18] * r5)
			r5 = (K[24] * r8)
			r8 = (r6 * K[30])
			r9 = (K[17] * r7)
			r7 = (r6 * K[23])
			r10 = fma(r5, K[25], r8)
			r8 = (r6 * K[19])
			r11 = fma(r5, K[28], r7)
			r7 = fma(K[21], r9, r10)
			r10 = (0.0 * r6)
			r6 = fma(r5, K[26], r8)
			r8 = fma(K[27], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r5, r10)
			r5 = fma(K[29], r9, r6)
			r6 = (0.0 + r8)
			r8 = (r11 * K[8])
			r10 = fma(0.0, r9, r7)
			r9 = (r11 * K[15])
			r7 = (0.0 + r5)
			r5 = (r11 * K[22])
			r11 = fma(r6, K[16], r8)
			r8 = (r10 + 1.0)
			r10 = fma(r6, K[9], r9)
			r9 = fma(r6, K[20], r5)
			r6 = fma(r7, K[12], r11)
			r11 = fma(r7, K[10], r10)
			r10 = fma(r7, K[7], r9)
			r9 = fma(K[13], r8, r6)
			r6 = fma(K[14], r8, r11)
			r11 = fma(K[11], r8, r10)
			r10 = (r9 * W[9][1])
			r8 = (r9 * W[11][1])
			r7 = (r9 * W[10][1])
			r5 = (r9 * W[8][1])
			r9 = fma(r6, W[9][2], r10)
			r10 = fma(r6, W[11][2], r8)
			r8 = fma(r6, W[10][2], r7)
			r7 = fma(r6, W[8][2], r5)
			r5 = fma(r11, W[9][3], r9)
			r9 = fma(r11, W[11][3], r10)
			r10 = fma(r11, W[10][3], r8)
			r8 = fma(r11, W[8][3], r7)
			r11 = (r5 + W[9][4])
			r5 = (r9 + W[11][4])
			r9 = (r10 + W[10][4])
			r10 = (r8 + W[8][4])
			r3 = r10
			r4 = r11
			r1 = r9
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

