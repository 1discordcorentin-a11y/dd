-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_impact__wind_blue.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41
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
			K[12] = r5
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[23] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[16] = r10
			else
				K[16] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[9] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[24] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[12] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[23] = r11
			end
			if (not r12) then
				K[24] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[17] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[11] = r12
			else
				K[11] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[21] = r12
			else
				K[21] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[17] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 + r9)
			r11 = (r9 + r6)
			r2 = (r4 + r6)
			r5 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r2, 0.5, (-0.5))
			r2 = (r4 * 2.0)
			r10 = floor(r2)
			r2 = (r10 > 0.0)
			r7 = (r2 and 1.0 or 0.0)
			r2 = (r10 < 0.0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = (r3 + 0)
			r8 = (0.0 - r10)
			r10 = (r7 + r8)
			r8 = (r9 * 2.0)
			r7 = floor(r8)
			r8 = fma(r2, 15.250000698491947, 1)
			r14 = fma(r2, 8.9767502764631129, 0)
			r15 = fma(r2, 15.250000698491947, 1)
			r2 = (r6 * 2.0)
			r16 = (r3 + (-0.079999998211860657))
			r17 = floor(r2)
			r2 = (r3 + (-0.28999999165534973))
			r18 = (r3 + (-0.18000000715255737))
			r19 = fma(7.4999993294478067, r16, 2.2200000286102295)
			r20 = fma(5.7185990465939893, r16, 0.71814000606536865)
			r21 = fma(7.4999993294478067, r16, 2.2200000286102295)
			r16 = (r3 + (-0.41999998688697815))
			r22 = fma(4.307692025540133, r2, 3.5799999237060547)
			r23 = fma(2.9776922731286661, r2, 1.6528999805450439)
			r24 = fma(4.307692025540133, r2, 3.5799999237060547)
			r2 = fma(5.5454543730443913, r18, 2.9700000286102295)
			r25 = fma(3.2990915438065751, r18, 1.2899999618530273)
			r26 = fma(5.5454543730443913, r18, 2.9700000286102295)
			r18 = (r7 > 0.0)
			r27 = (r18 and 1.0 or 0.0)
			r18 = (r3 + (-0.5899999737739563))
			r28 = fma(r16, 2.9411766974571432, 4.1399998664855957)
			r29 = fma(r16, (-0.42041122650064788), 2.0399999618530273)
			r30 = fma(r16, 2.9411766974571432, 4.1399998664855957)
			r16 = (r7 < 0.0)
			r7 = (r16 and 1.0 or 0.0)
			r16 = (r5 * 0)
			r5 = (r17 > 0.0)
			r31 = (r5 and 1.0 or 0.0)
			r5 = (r12 * 0)
			r12 = (r17 < 0.0)
			r17 = (r12 and 1.0 or 0.0)
			r12 = (r11 * 0)
			r11 = fma(r18, 1.7073176617709935, 4.6399998664855957)
			r32 = fma(r18, (-0.55739032855095738), 1.9685300588607788)
			r33 = fma(r18, 1.7073176617709935, 4.6399998664855957)
			r18 = (0.0 - r7)
			r7 = (r27 + r18)
			r27 = (0.0 - r17)
			r17 = (r31 + r27)
			r31 = fma(r16, 2.0, 0)
			r16 = fma(r5, 2.0, 0)
			r5 = fma(r12, 2.0, 0)
			r12 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r34 = (r3 >= 0)
			r35 = (r34 and 1.0 or 0.0)
			r34 = (r3 >= 0.079999998211860657)
			r36 = (r34 and 1.0 or 0.0)
			r34 = (r7 * 0)
			r7 = fma(r35, 0, 0)
			r37 = fma(r35, (-1), 1)
			r38 = fma(r35, (-1), 1)
			r39 = (0.0 - r36)
			r40 = fma(r35, r39, r35)
			r35 = (r17 * 0)
			r17 = (r3 >= 0.18000000715255737)
			r39 = (r17 and 1.0 or 0.0)
			r17 = fma(r8, r40, r38)
			r38 = (r3 >= 0.28999999165534973)
			r8 = (r38 and 1.0 or 0.0)
			r38 = (0.0 - r39)
			r41 = fma(r36, r38, r36)
			r38 = fma(r14, r40, r7)
			r14 = fma(r15, r40, r37)
			r15 = (r10 * 0)
			r10 = (r31 * r34)
			r37 = (r34 * r12)
			r34 = fma(r19, r41, r17)
			r17 = (0.0 - r8)
			r19 = fma(r39, r17, r39)
			r17 = fma(r20, r41, r38)
			r38 = fma(r21, r41, r14)
			r14 = (r3 >= 0.41999998688697815)
			r41 = (r14 and 1.0 or 0.0)
			r14 = (r16 * r35)
			r21 = fma(r10, (-2.0), r31)
			r31 = (r5 * r15)
			r10 = (r35 * r27)
			r35 = (r15 * r18)
			r15 = fma(r37, (-2.0), r12)
			r12 = fma(r2, r19, r34)
			r34 = fma(r25, r19, r17)
			r25 = fma(r26, r19, r38)
			r26 = (0.0 - r41)
			r38 = fma(r8, r26, r8)
			r8 = fma(r31, (-2.0), r5)
			r5 = (r3 >= 0.5899999737739563)
			r31 = (r5 and 1.0 or 0.0)
			r5 = fma(r10, (-2.0), r27)
			r27 = fma(r35, (-2.0), r18)
			r18 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = fma(r22, r38, r12)
			r12 = fma(r23, r38, r34)
			r23 = A.ScaleAttr[2]
			r34 = fma(r24, r38, r25)
			r25 = (0.0 - r31)
			r38 = fma(r41, r25, r41)
			r41 = (r3 >= 1)
			r3 = (r41 and 1.0 or 0.0)
			r41 = (r9 + (-0.5))
			r9 = fma(r18, 1.0471975803375244, r15)
			r18 = fma(r4, 6.2831854820251465, r27)
			r4 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r25 = fma(r14, (-2.0), r16)
			r16 = fma(r30, r38, r34)
			r30 = A.ScaleAttr[3]
			r34 = fma(r28, r38, r6)
			r6 = (0.0 - r3)
			r28 = fma(r31, r6, r31)
			r6 = fma(r29, r38, r12)
			r12 = fma(r41, 0, r5)
			r41 = fma(r21, r1, r9)
			r21 = fma(r8, r1, r18)
			r8 = A.ScaleAttr[4]
			r18 = fma(r11, r28, r34)
			r11 = fma(r32, r28, r6)
			r32 = fma(r25, r1, r12)
			r12 = fma(r33, r28, r16)
			r33 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r28 = A.LocalVecAttr[3]
			r25 = sin(r41)
			r6 = fma(r3, 5.3400001525878906, r18)
			r18 = cos(r41)
			r41 = (r1 + D[2][4])
			r1 = sin(r21)
			r34 = fma(r3, 1.7400000095367432, r11)
			r11 = cos(r21)
			r21 = fma(r3, 5.3400001525878906, r12)
			K[19] = sin(r32)
			r12 = (r13 * r6)
			r13 = (r34 * r23)
			r34 = cos(r32)
			r32 = (r21 * r30)
			K[20] = (r12 * D[3][2])
			r12 = (r1 * r18)
			r30 = (r11 * r25)
			K[25] = (r13 * D[3][3])
			r13 = (r11 * r18)
			r21 = (r1 * r25)
			r23 = (0.0 - r12)
			K[10] = fma(K[19], r30, r23)
			r23 = (r41 * (-0.15200313166341733))
			r6 = exp2(r23)
			r23 = fma(r6, (-9.4912190572137671), 9.4912190572137671)
			r6 = (0.0 - r23)
			r23 = (r41 + r6)
			r6 = (r23 * 9.9999976158147774)
			r23 = (r6 * 0)
			r6 = (r23 * 0)
			r3 = (r23 * (-1))
			r9 = (r23 * 0)
			r23 = (r41 * (-0.15200313166341733))
			r41 = exp2(r23)
			r23 = fma(r41, (-9.9999976158147774), 9.9999976158147774)
			K[13] = (r11 * r34)
			K[14] = (r32 * D[3][4])
			K[18] = fma(K[19], r21, r13)
			r32 = fma(r23, r16, r3)
			K[22] = (r25 * r34)
			r25 = fma(r23, r33, r6)
			K[27] = fma(K[19], r13, r21)
			K[26] = (r1 * r34)
			r1 = (0.0 - r30)
			K[7] = fma(K[19], r12, r1)
			r1 = fma(r25, r8, r4)
			r25 = fma(r32, r8, r27)
			r27 = fma(r23, r28, r9)
			K[29] = (r18 * r34)
			r34 = (r1 * D[4][1])
			r18 = fma(r27, r8, r15)
			r8 = (r1 * D[5][1])
			r15 = fma(r25, D[4][2], r34)
			r34 = (r1 * D[6][1])
			r1 = fma(r25, D[5][2], r8)
			r8 = fma(r18, D[4][3], r15)
			r15 = fma(r25, D[6][2], r34)
			r25 = fma(r18, D[5][3], r1)
			K[28] = (r8 + D[4][4])
			r8 = fma(r18, D[6][3], r15)
			K[8] = (r25 + D[5][4])
			K[15] = (r8 + D[6][4])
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
			r5 = fma(0.5, 0.30000001192092896, r6)
			r6 = (K[25] * r5)
			r5 = (K[20] * r8)
			r8 = (r6 * K[10])
			r9 = (K[14] * r7)
			r7 = (r6 * K[18])
			r10 = fma(r5, K[13], r8)
			r8 = (r6 * K[22])
			r11 = fma(r5, K[26], r7)
			r7 = fma(K[27], r9, r10)
			r10 = (0.0 * r6)
			r6 = (0.0 - r5)
			r12 = fma(K[19], r6, r8)
			r6 = fma(K[7], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r5, r10)
			r10 = fma(K[29], r9, r12)
			r12 = (0.0 + r6)
			r6 = (r11 * K[30])
			r5 = (r11 * K[16])
			r8 = (0.0 + r10)
			r10 = fma(r12, K[9], r6)
			r6 = fma(0.0, r9, r7)
			r7 = (r11 * K[12])
			r11 = fma(r12, K[24], r5)
			r5 = fma(r8, K[11], r10)
			r10 = (r6 + 1.0)
			r6 = fma(r12, K[23], r7)
			r12 = fma(r8, K[21], r11)
			r11 = fma(K[28], r10, r5)
			r5 = fma(r8, K[17], r6)
			r6 = fma(K[8], r10, r12)
			r12 = (r11 * W[0][1])
			r8 = (r11 * W[1][1])
			r7 = fma(K[15], r10, r5)
			r5 = (r11 * W[2][1])
			r10 = fma(r6, W[0][2], r12)
			r12 = fma(r6, W[1][2], r8)
			r8 = (r11 * W[3][1])
			r9 = (r11 * W[11][1])
			r13 = (r11 * W[9][1])
			r14 = fma(r6, W[2][2], r5)
			r5 = fma(r7, W[0][3], r10)
			r10 = fma(r7, W[1][3], r12)
			r12 = fma(r6, W[3][2], r8)
			r8 = (r11 * W[8][1])
			r11 = fma(r6, W[11][2], r9)
			r9 = fma(r7, W[2][3], r14)
			r14 = (r5 + W[0][4])
			r5 = (r10 + W[1][4])
			r10 = fma(r7, W[3][3], r12)
			r12 = fma(r6, W[9][2], r13)
			r13 = fma(r6, W[8][2], r8)
			r8 = (r9 + W[2][4])
			r9 = (r14 * W[7][1])
			r6 = (r14 * W[6][1])
			r14 = (r10 + W[3][4])
			r10 = fma(r7, W[11][3], r11)
			r11 = fma(r7, W[9][3], r12)
			r12 = (r8 + 0.05000000074505806)
			r8 = fma(r5, W[7][2], r9)
			r9 = fma(r5, W[6][2], r6)
			r6 = fma(r7, W[8][3], r13)
			r13 = (r10 + W[11][4])
			r10 = (r11 + W[9][4])
			r2 = r13
			r11 = fma(r12, W[7][3], r8)
			r4 = r10
			r10 = fma(r12, W[6][3], r9)
			r12 = (r6 + W[8][4])
			r6 = fma(r14, W[7][4], r11)
			r3 = r12
			r12 = fma(r14, W[6][4], r10)
			r14 = (1.0 / r6)
			r6 = (r12 * r14)
			r12 = (r6 * r13)
			r1 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

