-- oink.industries
-- lua source: lua/zarev/vp/za0085/ew0085_charge__circle.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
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
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = (r3 + 0)
			r2 = (r3 >= 0)
			r6 = (r2 and 1.0 or 0.0)
			r2 = (r3 >= 0.33000001311302185)
			r7 = (r2 and 1.0 or 0.0)
			r2 = fma(r5, 0.21212118201785737, 0.18999999761581421)
			r8 = fma(r5, 0.21212118201785737, 0.18999999761581421)
			r9 = fma(r5, 0.21212118201785737, 0.18999999761581421)
			r5 = fma(r6, (-0.18999999761581421), 0.18999999761581421)
			r10 = fma(r6, (-0.18999999761581421), 0.18999999761581421)
			r11 = fma(r6, (-0.18999999761581421), 0.18999999761581421)
			r12 = (0.0 - r7)
			r13 = fma(r6, r12, r6)
			r12 = (r3 + (-0.33000001311302185))
			r6 = (r3 + (-0.64999997615814209))
			r14 = (r3 >= 0.64999997615814209)
			r15 = (r14 and 1.0 or 0.0)
			r14 = fma(r2, r13, r5)
			r5 = fma(0.3125001105945685, r12, 0.25999999046325684)
			r2 = fma(0.99999971616840966, r6, 0.36000001430511475)
			r16 = (r3 >= 0.86000001430511475)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r15)
			r18 = fma(r7, r16, r7)
			r7 = fma(0.3125001105945685, r12, 0.25999999046325684)
			r16 = fma(0.3125001105945685, r12, 0.25999999046325684)
			r12 = fma(r8, r13, r10)
			r10 = A.ScaleAttr[2]
			r8 = (r3 + (-0.86000001430511475))
			r19 = (0.0 - r17)
			r20 = fma(r15, r19, r15)
			r19 = fma(r5, r18, r14)
			r14 = (r3 >= 0.9100000262260437)
			r5 = (r14 and 1.0 or 0.0)
			r14 = fma(r9, r13, r11)
			r11 = A.ScaleAttr[3]
			r9 = fma(0.99999971616840966, r6, 0.36000001430511475)
			r13 = fma(0.99999971616840966, r6, 0.36000001430511475)
			r6 = (r3 >= 1)
			r15 = (r6 and 1.0 or 0.0)
			r6 = fma(r2, r20, r19)
			r2 = fma(r8, 22.999995231629555, 0.56999999284744263)
			r19 = fma(r7, r18, r12)
			r7 = (0.0 - r5)
			r12 = fma(r17, r7, r17)
			r17 = A.ScaleAttr[4]
			r7 = (r3 + (-0.9100000262260437))
			r3 = fma(r16, r18, r14)
			r16 = fma(r8, 22.999995231629555, 0.56999999284744263)
			r18 = fma(r8, 22.999995231629555, 0.56999999284744263)
			r8 = fma(r2, r12, r6)
			r6 = (0.0 - r15)
			r2 = fma(r5, r6, r5)
			r5 = fma(r7, 3.3333337748493492, 1.7200000286102295)
			r6 = A.LocalVecAttr[1]
			r14 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r22 = fma(r9, r20, r19)
			r9 = fma(r13, r20, r3)
			r13 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r3 = A.LocalPosAttr[3]
			r19 = (r1 + D[2][4])
			r1 = fma(r7, 3.3333337748493492, 1.7200000286102295)
			r23 = fma(r5, r2, r8)
			r8 = fma(r7, 3.3333337748493492, 1.7200000286102295)
			r7 = fma(r16, r12, r22)
			r16 = fma(r18, r12, r9)
			r9 = (r19 * r19)
			r18 = fma(r15, 2.0199999809265137, r23)
			r23 = fma(r1, r2, r7)
			r1 = fma(r8, r2, r16)
			r8 = (r9 * 0)
			r9 = (r4 * r18)
			r4 = fma(r15, 2.0199999809265137, r23)
			r23 = (r8 * 0.5)
			r18 = (r23 * 0)
			r23 = (r8 * 0.5)
			r16 = (r23 * (-1))
			r23 = (r8 * 0.5)
			r8 = (r23 * 0)
			r23 = fma(r15, 2.0199999809265137, r1)
			r1 = (r4 * r10)
			r4 = fma(r19, r6, r18)
			K[9] = (r9 * D[3][2])
			r9 = (r23 * r11)
			K[8] = (r1 * D[3][3])
			r1 = fma(r19, r14, r16)
			r14 = fma(r4, r17, r13)
			r13 = fma(r19, r21, r8)
			K[11] = (r9 * D[3][4])
			r9 = fma(r1, r17, r20)
			r20 = (r14 * D[4][1])
			r1 = fma(r13, r17, r3)
			r3 = (r14 * D[5][1])
			r17 = fma(r9, D[4][2], r20)
			r20 = (r14 * D[6][1])
			r14 = fma(r9, D[5][2], r3)
			r3 = fma(r1, D[4][3], r17)
			r17 = fma(r9, D[6][2], r20)
			r9 = fma(r1, D[5][3], r14)
			K[12] = (r3 + D[4][4])
			r3 = fma(r1, D[6][3], r17)
			K[7] = (r9 + D[5][4])
			K[10] = (r3 + D[6][4])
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[9] * r8)
			r8 = (K[8] * r5)
			r5 = (r6 * W[12][1])
			r9 = (r6 * W[13][1])
			r10 = (K[11] * r7)
			r7 = fma(r8, W[12][2], r5)
			r5 = (r6 * W[14][1])
			r6 = fma(r8, W[13][2], r9)
			r9 = fma(r10, W[12][3], r7)
			r7 = fma(r8, W[14][2], r5)
			r5 = fma(r10, W[13][3], r6)
			r6 = (r9 + W[12][4])
			r9 = fma(r10, W[14][3], r7)
			r10 = (r5 + W[13][4])
			r5 = (r6 + K[12])
			r6 = (r9 + W[14][4])
			r9 = (r10 + K[7])
			r10 = (r5 * W[9][1])
			r7 = (r5 * W[10][1])
			r8 = (r6 + K[10])
			r6 = (r5 * W[8][1])
			r11 = (r5 * W[11][1])
			r5 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[8][2], r6)
			r6 = fma(r9, W[11][2], r11)
			r11 = fma(r8, W[9][3], r5)
			r5 = fma(r9, W[10][2], r7)
			r7 = fma(r8, W[8][3], r10)
			r10 = fma(r8, W[11][3], r6)
			r6 = (r11 + W[9][4])
			r11 = fma(r8, W[10][3], r5)
			r8 = (r7 + W[8][4])
			r7 = (r11 + W[10][4])
			r11 = (r10 + W[11][4])
			r4 = r8
			r3 = r6
			r1 = r7
			r2 = r11
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

