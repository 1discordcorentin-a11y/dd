-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_impact__wind_blue_copy1.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r2)
			r7 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r4)
			r8 = (r6 > 0.0)
			r9 = sqrt(r7)
			r10 = (r5 > 0.0)
			r5 = A.RandomAttr[1]
			r11 = (r9 > 0.0)
			r12 = A.ScaleAttr[1]
			r13 = r6
			r6 = r9
			r9 = r12
			if (not r8) then
				r13 = 0
			end
			r14 = r13
			if r8 then
				r13 = rsq(r2)
				r14 = r13
			end
			K[27] = r14
			if (not r8) then
				r6 = 0
			end
			K[8] = r6
			if r10 then
				r6 = rsq(r4)
				r4 = r6
			else
				r4 = 0
			end
			r6 = r4
			if (not r10) then
				r6 = 0
			end
			K[16] = r6
			if r11 then
				r4 = rsq(r7)
				r7 = r4
			else
				r7 = 0
			end
			r4 = r7
			if r8 then
				r7 = (r14 * D[8][1])
				K[8] = r7
			end
			r7 = mn(0.0, r5)
			if r10 then
				r13 = (r6 * D[8][2])
				K[23] = r13
			else
				K[23] = 0
			end
			if r10 then
				r13 = (r6 * D[9][2])
				K[10] = r13
			else
				K[10] = 0
			end
			if r10 then
				r10 = (r6 * D[10][2])
				K[16] = r10
			end
			if (not r11) then
				r4 = 0
			end
			K[19] = r4
			r10 = (r7 + (-0.0))
			r7 = clamp(r10, 0.0, 1.0)
			if r11 then
				r10 = (r4 * D[8][3])
				K[26] = r10
			else
				K[26] = 0
			end
			if r11 then
				r10 = (r4 * D[9][3])
				K[28] = r10
			else
				K[28] = 0
			end
			if r11 then
				r11 = (r4 * D[10][3])
				K[19] = r11
			end
			r11 = (r7 + r12)
			if r8 then
				r12 = (r14 * D[9][1])
				r9 = r12
			end
			K[13] = r9
			if r8 then
				r9 = (r14 * D[10][1])
				K[27] = r9
			end
			if (not r8) then
				K[13] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r9 = A.RandomAttr[3]
			r14 = (r5 + r8)
			r12 = (r8 + r9)
			r7 = (r5 + r9)
			r4 = fma(r14, 0.5, (-0.5))
			r14 = fma(r12, 0.5, (-0.5))
			r12 = fma(r7, 0.5, (-0.5))
			r7 = (r5 * 2.0)
			r10 = floor(r7)
			r7 = (r10 > 0.0)
			r6 = (r7 and 1.0 or 0.0)
			r7 = (r10 < 0.0)
			r10 = (r7 and 1.0 or 0.0)
			r7 = (r8 * 2.0)
			r13 = (0.0 - r10)
			r10 = (r6 + r13)
			r6 = floor(r7)
			r7 = (r9 * 2.0)
			r13 = (r3 + 0)
			r2 = floor(r7)
			r7 = (r3 + (-0.18000000715255737))
			r15 = (r3 + (-0.28999999165534973))
			r16 = fma(r13, 15.250000698491947, 1)
			r17 = fma(r13, 8.9767502764631129, 0)
			r18 = fma(r13, 15.250000698491947, 1)
			r13 = (r3 + (-0.079999998211860657))
			r19 = fma(5.5454543730443913, r7, 2.9700000286102295)
			r20 = fma(3.2990915438065751, r7, 1.2899999618530273)
			r21 = fma(5.5454543730443913, r7, 2.9700000286102295)
			r7 = fma(4.307692025540133, r15, 3.5799999237060547)
			r22 = fma(2.9776922731286661, r15, 1.6528999805450439)
			r23 = fma(7.4999993294478067, r13, 2.2200000286102295)
			r24 = fma(5.7185990465939893, r13, 0.71814000606536865)
			r25 = fma(7.4999993294478067, r13, 2.2200000286102295)
			r13 = fma(4.307692025540133, r15, 3.5799999237060547)
			r15 = (r3 + (-0.41999998688697815))
			r26 = (r6 > 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (r3 + (-0.5899999737739563))
			r28 = (r2 > 0.0)
			r29 = (r28 and 1.0 or 0.0)
			r28 = (r6 < 0.0)
			r6 = (r28 and 1.0 or 0.0)
			r28 = (r2 < 0.0)
			r2 = (r28 and 1.0 or 0.0)
			r28 = (r4 * 0)
			r4 = (r14 * 0)
			r14 = (r12 * 0)
			r12 = fma(r15, 2.9411766974571432, 4.1399998664855957)
			r30 = fma(r15, (-0.42041122650064788), 2.0399999618530273)
			r31 = fma(r15, 2.9411766974571432, 4.1399998664855957)
			r15 = fma(r26, 1.7073176617709935, 4.6399998664855957)
			r32 = fma(r26, (-0.55739032855095738), 1.9685300588607788)
			r33 = fma(r26, 1.7073176617709935, 4.6399998664855957)
			r26 = (0.0 - r6)
			r6 = (r27 + r26)
			r27 = (0.0 - r2)
			r2 = (r29 + r27)
			r29 = fma(r28, 2.0, 0)
			r28 = fma(r4, 2.0, 0)
			r4 = fma(r14, 2.0, 0)
			r14 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r34 = (r3 >= 0)
			r35 = (r34 and 1.0 or 0.0)
			r34 = (r3 >= 0.079999998211860657)
			r36 = (r34 and 1.0 or 0.0)
			r34 = (r2 * 0)
			r2 = (r10 * 0)
			r10 = fma(r35, (-1), 1)
			r37 = fma(r35, (-1), 1)
			r38 = fma(r35, 0, 0)
			r39 = (0.0 - r36)
			r40 = fma(r35, r39, r35)
			r39 = (r3 >= 0.18000000715255737)
			r35 = (r39 and 1.0 or 0.0)
			r39 = (r28 * r34)
			r41 = fma(r16, r40, r37)
			r16 = (0.0 - r35)
			r37 = fma(r36, r16, r36)
			r16 = fma(r18, r40, r10)
			r18 = (r3 >= 0.28999999165534973)
			r10 = (r18 and 1.0 or 0.0)
			r18 = (r34 * r27)
			r34 = fma(r17, r40, r38)
			r38 = (r6 * 0)
			r6 = fma(r23, r37, r41)
			r23 = fma(r25, r37, r16)
			r25 = (0.0 - r10)
			r16 = fma(r35, r25, r35)
			r25 = fma(r18, (-2.0), r27)
			r27 = fma(r24, r37, r34)
			r34 = (r29 * r38)
			r24 = (r3 >= 0.41999998688697815)
			r37 = (r24 and 1.0 or 0.0)
			r24 = (r38 * r14)
			r38 = fma(r21, r16, r23)
			r23 = (r4 * r2)
			r21 = fma(r20, r16, r27)
			r27 = (r2 * r26)
			r2 = fma(r19, r16, r6)
			r16 = (0.0 - r37)
			r6 = fma(r10, r16, r10)
			r10 = (r3 >= 0.5899999737739563)
			r16 = (r10 and 1.0 or 0.0)
			r10 = fma(r34, (-2.0), r29)
			r29 = fma(r24, (-2.0), r14)
			r14 = fma(r27, (-2.0), r26)
			r26 = (r5 + (-0.5))
			r5 = (r9 + (-0.5))
			r9 = fma(r7, r6, r2)
			r2 = fma(r13, r6, r38)
			r38 = A.ScaleAttr[2]
			r13 = (0.0 - r16)
			r7 = fma(r37, r13, r37)
			r37 = fma(r22, r6, r21)
			r6 = A.ScaleAttr[4]
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r39, (-2.0), r28)
			r28 = fma(r23, (-2.0), r4)
			r23 = (r8 + (-0.5))
			r8 = fma(r26, 1.0471975803375244, r29)
			r29 = fma(r5, 6.2831854820251465, r14)
			r5 = fma(r12, r7, r9)
			r9 = A.ScaleAttr[3]
			r12 = (0.0 - r3)
			r14 = fma(r16, r12, r16)
			r12 = fma(r30, r7, r37)
			r30 = fma(r23, 0, r25)
			r25 = fma(r10, r1, r8)
			r8 = fma(r28, r1, r29)
			r29 = fma(r31, r7, r2)
			r31 = fma(r15, r14, r5)
			r15 = fma(r32, r14, r12)
			r32 = fma(r22, r1, r30)
			r30 = fma(r33, r14, r29)
			r33 = A.LocalVecAttr[1]
			r29 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r22 = sin(r8)
			r12 = (r1 + D[2][4])
			r1 = cos(r8)
			r8 = fma(r3, 5.3400001525878906, r31)
			r31 = sin(r25)
			r5 = fma(r3, 1.7400000095367432, r15)
			r15 = cos(r25)
			r25 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r28 = fma(r3, 5.3400001525878906, r30)
			K[29] = sin(r32)
			r30 = cos(r32)
			r32 = (r11 * r8)
			r8 = (r5 * r38)
			r5 = (r28 * r9)
			K[30] = (r32 * D[3][2])
			r32 = (r1 * r31)
			r28 = (r22 * r15)
			K[25] = (r8 * D[3][3])
			r8 = (r1 * r15)
			r9 = (r22 * r31)
			r38 = (0.0 - r28)
			K[11] = fma(K[29], r32, r38)
			r38 = (r12 * (-0.15200313166341733))
			r11 = exp2(r38)
			r38 = fma(r11, (-9.4912190572137671), 9.4912190572137671)
			r11 = (0.0 - r38)
			r38 = (r12 + r11)
			r11 = (r38 * 9.9999976158147774)
			r38 = (r11 * 0)
			r11 = (r38 * 0)
			r3 = (r38 * (-1))
			r10 = (r38 * 0)
			r38 = (r12 * (-0.15200313166341733))
			r12 = exp2(r38)
			r38 = fma(r12, (-9.9999976158147774), 9.9999976158147774)
			K[14] = (r5 * D[3][4])
			K[15] = (r1 * r30)
			K[18] = fma(K[29], r9, r8)
			r1 = fma(r38, r33, r11)
			K[22] = fma(K[29], r8, r9)
			K[20] = (r22 * r30)
			r22 = fma(r38, r29, r3)
			K[24] = (r31 * r30)
			r31 = fma(r38, r14, r10)
			r14 = (0.0 - r32)
			K[7] = fma(K[29], r28, r14)
			r14 = fma(r1, r6, r25)
			r1 = fma(r31, r6, r7)
			r31 = fma(r22, r6, r2)
			K[12] = (r15 * r30)
			r30 = (r14 * D[4][1])
			r15 = (r14 * D[6][1])
			r22 = (r14 * D[5][1])
			r14 = fma(r31, D[4][2], r30)
			r30 = fma(r31, D[5][2], r22)
			r22 = fma(r1, D[4][3], r14)
			r14 = fma(r31, D[6][2], r15)
			r15 = fma(r1, D[5][3], r30)
			K[21] = (r22 + D[4][4])
			r22 = fma(r1, D[6][3], r14)
			K[17] = (r15 + D[5][4])
			K[9] = (r22 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r5 = (K[30] * r8)
			r8 = (r6 * K[11])
			r9 = (K[14] * r7)
			r7 = (r6 * K[18])
			r10 = fma(r5, K[15], r8)
			r8 = fma(r5, K[20], r7)
			r7 = fma(K[22], r9, r10)
			r10 = (r6 * K[24])
			r11 = fma(K[7], r9, r8)
			r8 = (0.0 + r7)
			r7 = (0.0 * r6)
			r6 = (0.0 - r5)
			r12 = fma(K[29], r6, r10)
			r6 = (0.0 + r11)
			r11 = (r8 * K[8])
			r10 = fma(0.0, r5, r7)
			r7 = fma(K[12], r9, r12)
			r12 = fma(r6, K[23], r11)
			r11 = (r8 * K[13])
			r5 = fma(0.0, r9, r10)
			r10 = (0.0 + r7)
			r7 = (r8 * K[27])
			r8 = fma(r6, K[10], r11)
			r11 = fma(r10, K[26], r12)
			r12 = (r5 + 1.0)
			r5 = fma(r6, K[16], r7)
			r6 = fma(r10, K[28], r8)
			r8 = fma(K[21], r12, r11)
			r11 = fma(r10, K[19], r5)
			r5 = fma(K[17], r12, r6)
			r6 = (r8 * W[0][1])
			r10 = (r8 * W[2][1])
			r7 = fma(K[9], r12, r11)
			r12 = (r8 * W[1][1])
			r11 = fma(r5, W[0][2], r6)
			r6 = fma(r5, W[2][2], r10)
			r10 = (r8 * W[3][1])
			r9 = (r8 * W[9][1])
			r13 = (r8 * W[8][1])
			r14 = fma(r5, W[1][2], r12)
			r12 = fma(r7, W[0][3], r11)
			r11 = fma(r7, W[2][3], r6)
			r6 = fma(r5, W[9][2], r9)
			r9 = fma(r5, W[8][2], r13)
			r13 = fma(r7, W[1][3], r14)
			r14 = (r12 + W[0][4])
			r12 = fma(r5, W[3][2], r10)
			r10 = (r11 + W[2][4])
			r11 = fma(r7, W[9][3], r6)
			r6 = fma(r7, W[8][3], r9)
			r9 = (r13 + W[1][4])
			r13 = (r14 * W[7][1])
			r15 = fma(r7, W[3][3], r12)
			r12 = (r10 + 0.05000000074505806)
			r10 = (r14 * W[6][1])
			r14 = (r11 + W[9][4])
			r11 = (r6 + W[8][4])
			r4 = r14
			r14 = fma(r9, W[7][2], r13)
			r3 = r11
			r11 = (r15 + W[3][4])
			r15 = fma(r9, W[6][2], r10)
			r10 = (r8 * W[11][1])
			r8 = fma(r12, W[7][3], r14)
			r14 = fma(r12, W[6][3], r15)
			r12 = fma(r5, W[11][2], r10)
			r10 = fma(r11, W[7][4], r8)
			r8 = (1.0 / r10)
			r10 = fma(r11, W[6][4], r14)
			r11 = fma(r7, W[11][3], r12)
			r7 = (r11 + W[11][4])
			r2 = r7
			r11 = (r10 * r8)
			r10 = (r11 * r7)
			r1 = r10
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

