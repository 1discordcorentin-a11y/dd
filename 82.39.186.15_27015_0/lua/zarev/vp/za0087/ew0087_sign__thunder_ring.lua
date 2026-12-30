-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_sign__thunder_ring.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[25] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[28] = r6
			else
				K[28] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[30] = r6
			else
				K[30] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[25] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r4 * 2.0)
			r10 = floor(r7)
			r7 = (r2 + r11)
			r12 = (r4 + r11)
			r9 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r12, 0.5, (-0.5))
			r12 = (r10 < 0.0)
			r6 = (r12 and 1.0 or 0.0)
			r12 = (r10 > 0.0)
			r10 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r13 = fma(r12, 0.59090912323599032, 0.019999999552965164)
			r14 = fma(r12, 1.0454546378171152, 0.5899999737739563)
			r15 = fma(r12, 0.59090912323599032, 0.019999999552965164)
			r12 = (r11 * 2.0)
			r16 = (r3 + (-0.2199999988079071))
			r17 = floor(r12)
			r12 = (0.0 - r6)
			r6 = (r12 + r10)
			r12 = (r2 * 2.0)
			r10 = floor(r12)
			r12 = (r3 + (-0.43999999761581421))
			r18 = (r3 + (-0.6600000262260437))
			r19 = fma(0.54545457008456411, r16, 0.15000000596046448)
			r20 = fma(0.63636357478858974, r16, 0.81999999284744263)
			r21 = fma(0.54545457008456411, r16, 0.15000000596046448)
			r16 = fma(r12, 0.90909073668080198, 0.27000001072883606)
			r22 = fma(r12, 0.40909073668080198, 0.95999997854232788)
			r23 = fma(r12, 0.90909073668080198, 0.27000001072883606)
			r12 = fma(r18, 1.1764706965136364, 0.4699999988079071)
			r24 = fma(r18, 0.35294121771948056, 1.0499999523162842)
			r25 = fma(r18, 1.1764706965136364, 0.4699999988079071)
			r18 = (r10 < 0.0)
			r26 = (r18 and 1.0 or 0.0)
			r18 = (r10 > 0.0)
			r10 = (r18 and 1.0 or 0.0)
			r18 = (r3 >= 0)
			r27 = (r18 and 1.0 or 0.0)
			r18 = (r17 < 0.0)
			r28 = (r18 and 1.0 or 0.0)
			r18 = (r17 > 0.0)
			r17 = (r18 and 1.0 or 0.0)
			r18 = (r9 * 0)
			r9 = (r3 >= 0.2199999988079071)
			r29 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r26)
			r26 = (r9 + r10)
			r9 = fma(r27, (-0.019999999552965164), 0.019999999552965164)
			r10 = (0.0 - r28)
			r28 = (r10 + r17)
			r17 = fma(r27, (-0.5899999737739563), 0.5899999737739563)
			r10 = fma(r27, (-0.019999999552965164), 0.019999999552965164)
			r30 = (0.0 - r29)
			r31 = fma(r27, r30, r27)
			r27 = (r7 * 0)
			r7 = fma(r18, 2.0, 0)
			r18 = A.InitRotateAttr[1]
			r30 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r33 = (r5 * 0)
			r5 = (r26 * 0)
			r26 = (r3 >= 0.43999999761581421)
			r34 = (r26 and 1.0 or 0.0)
			r26 = fma(r14, r31, r17)
			r14 = fma(r15, r31, r10)
			r15 = fma(r33, 2.0, 0)
			r33 = (r3 >= 0.6600000262260437)
			r10 = (r33 and 1.0 or 0.0)
			r33 = fma(r13, r31, r9)
			r13 = (0.0 - r34)
			r31 = fma(r29, r13, r29)
			r13 = (r28 * 0)
			r28 = (r6 * 0)
			r6 = (0.0 - r10)
			r29 = fma(r34, r6, r34)
			r6 = fma(r20, r31, r26)
			r20 = A.ScaleAttr[2]
			r26 = fma(r21, r31, r14)
			r21 = A.ScaleAttr[3]
			r14 = fma(r19, r31, r33)
			r31 = (r7 * r5)
			r33 = (r15 * r13)
			r19 = fma(r27, 2.0, 0)
			r27 = fma(r23, r29, r26)
			r23 = fma(r16, r29, r14)
			r16 = A.ScaleAttr[4]
			r14 = fma(r31, (-2.0), r7)
			r7 = fma(r33, (-2.0), r15)
			r15 = (r5 * r18)
			r5 = (r1 + D[2][4])
			r33 = (r3 >= 1)
			r3 = (r33 and 1.0 or 0.0)
			r33 = A.LocalVecAttr[1]
			r31 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r34 = fma(r22, r29, r6)
			r6 = (r19 * r28)
			r22 = (r28 * r32)
			r28 = fma(r15, (-2.0), r18)
			r18 = (0.0 - r3)
			r15 = fma(r10, r18, r10)
			r10 = (r13 * r30)
			r13 = (r11 + (-0.5))
			r11 = fma(r22, (-2.0), r32)
			r22 = (r4 + (-0.5))
			r4 = fma(r6, (-2.0), r19)
			r6 = fma(r12, r15, r23)
			r23 = fma(r24, r15, r34)
			r34 = fma(r10, (-2.0), r30)
			r10 = fma(r22, 0, r28)
			r22 = fma(r25, r15, r27)
			r27 = fma(r13, 0, r11)
			r13 = (r2 + (-0.5))
			r2 = ((-0.029146317580716615) * r5)
			r11 = exp2(r2)
			r2 = fma((-49.498363421199251), r11, 49.498363421199251)
			r11 = (0.0 - r2)
			r2 = (r11 + r5)
			r11 = (r2 * 50.000047683761295)
			r2 = (r11 * 0)
			r11 = (r2 * 0)
			r25 = (r2 * (-1))
			r15 = (r2 * 0)
			r2 = ((-0.029146317580716615) * r5)
			r5 = exp2(r2)
			r2 = fma(r5, (-50.000047683761295), 50.000047683761295)
			r5 = fma(r13, 0, r34)
			r34 = fma(r3, 1.1699999570846558, r23)
			r23 = fma(r14, r1, r10)
			r14 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r28 = fma(r4, r1, r27)
			r4 = fma(r3, 0.87000000476837158, r6)
			r6 = fma(r3, 0.87000000476837158, r22)
			r22 = fma(r7, r1, r5)
			r7 = (r34 * r20)
			r20 = fma(r2, r33, r11)
			r11 = (r8 * r4)
			r4 = cos(r28)
			r8 = sin(r28)
			K[22] = (r7 * D[3][3])
			r7 = sin(r23)
			r28 = cos(r23)
			r23 = (r6 * r21)
			r6 = cos(r22)
			K[19] = (r11 * D[3][2])
			r11 = sin(r22)
			r22 = fma(r2, r31, r25)
			r25 = fma(r2, r26, r15)
			K[8] = (r23 * D[3][4])
			K[26] = (0.0 - r8)
			r23 = fma(r20, r16, r14)
			K[11] = (r4 * r28)
			r20 = (r28 * r6)
			K[9] = (r4 * r6)
			r14 = (r7 * r11)
			r26 = (r7 * r6)
			r6 = (r28 * r11)
			K[12] = (r4 * r7)
			K[15] = (r4 * r11)
			K[14] = fma(r8, r20, r14)
			r11 = (0.0 - r6)
			K[17] = fma(r8, r26, r11)
			r11 = (0.0 - r26)
			K[16] = fma(r8, r6, r11)
			r11 = fma(r22, r16, r10)
			K[23] = fma(r8, r14, r20)
			r8 = (r23 * D[4][1])
			r14 = (r23 * D[6][1])
			r20 = fma(r25, r16, r13)
			r16 = (r23 * D[5][1])
			r23 = fma(r11, D[4][2], r8)
			r8 = fma(r11, D[6][2], r14)
			r14 = fma(r11, D[5][2], r16)
			r11 = fma(r20, D[4][3], r23)
			r23 = fma(r20, D[6][3], r8)
			r8 = fma(r20, D[5][3], r14)
			K[24] = (r11 + D[4][4])
			K[18] = (r8 + D[5][4])
			K[21] = (r23 + D[6][4])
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
			r8 = fma(0.5, (-0.25), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[22] * r8)
			r8 = (K[19] * r6)
			r6 = (r5 * K[26])
			r9 = (K[8] * r7)
			r7 = (r5 * K[11])
			r10 = fma(r8, K[9], r6)
			r6 = (r5 * K[12])
			r11 = (0.0 * r5)
			r5 = fma(r8, K[14], r7)
			r7 = fma(K[15], r9, r10)
			r10 = fma(r8, K[17], r6)
			r6 = fma(K[16], r9, r5)
			r5 = (0.0 + r7)
			r7 = fma(0.0, r8, r11)
			r8 = (0.0 + r6)
			r6 = (r5 * K[29])
			r11 = fma(K[23], r9, r10)
			r10 = fma(0.0, r9, r7)
			r7 = (r5 * K[28])
			r9 = fma(r8, K[30], r6)
			r6 = (0.0 + r11)
			r11 = fma(r8, K[7], r7)
			r7 = (r5 * K[27])
			r5 = fma(r6, K[20], r9)
			r9 = (r10 + 1.0)
			r10 = fma(r6, K[13], r11)
			r11 = fma(r8, K[25], r7)
			r8 = fma(K[24], r9, r5)
			r5 = fma(r6, K[10], r11)
			r6 = fma(K[18], r9, r10)
			r10 = (r8 * W[0][1])
			r11 = (r8 * W[1][1])
			r7 = fma(K[21], r9, r5)
			r9 = (r8 * W[2][1])
			r5 = (r8 * W[9][1])
			r12 = fma(r6, W[0][2], r10)
			r10 = fma(r6, W[1][2], r11)
			r11 = fma(r6, W[2][2], r9)
			r9 = (r8 * W[3][1])
			r13 = fma(r6, W[9][2], r5)
			r5 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r10)
			r10 = fma(r7, W[2][3], r11)
			r11 = fma(r6, W[3][2], r9)
			r9 = fma(r7, W[9][3], r13)
			r13 = (r5 + W[0][4])
			r5 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = fma(r7, W[3][3], r11)
			r11 = (r9 + W[9][4])
			r9 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0.075000002980232239)
			r12 = (r10 + W[3][4])
			r10 = fma(r5, W[7][2], r9)
			r9 = fma(r5, W[6][2], r14)
			r5 = (r8 * W[11][1])
			r14 = (r8 * W[8][1])
			r8 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r9)
			r9 = fma(r6, W[11][2], r5)
			r5 = fma(r6, W[8][2], r14)
			r6 = fma(r12, W[7][4], r8)
			r8 = fma(r12, W[6][4], r10)
			r10 = (1.0 / r6)
			r6 = fma(r7, W[11][3], r9)
			r9 = fma(r7, W[8][3], r5)
			r7 = (r6 + W[11][4])
			r6 = (r9 + W[8][4])
			r9 = (r8 * r10)
			r8 = (r9 * r7)
			r2 = r6
			r4 = r11
			r1 = r8
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

