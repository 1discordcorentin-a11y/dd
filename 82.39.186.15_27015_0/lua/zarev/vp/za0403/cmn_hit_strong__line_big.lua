-- oink.industries
-- lua source: lua/zarev/vp/za0403/cmn_hit_strong__line_big.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			r5 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = A.EmtMat2Attr[1]
			r8 = A.EmtMat2Attr[2]
			r9 = A.EmtMat2Attr[3]
			r10 = (r1 + D[2][4])
			r11 = A.EmtMat0Attr[1]
			r12 = A.EmtMat0Attr[2]
			r13 = A.EmtMat0Attr[3]
			r14 = A.EmtMat1Attr[1]
			r15 = A.EmtMat1Attr[2]
			r16 = A.EmtMat1Attr[3]
			r17 = (r10 * (-0.51457319739870866))
			r18 = exp2(r17)
			r17 = fma(r18, (-2.8036730775974545), 2.8036730775974545)
			r18 = (0.0 - r17)
			r17 = (r10 + r18)
			r18 = (r17 * 3.3333332008785725)
			r17 = (r18 * 0)
			r18 = (r17 * 0)
			r19 = (r17 * (-1))
			r20 = (r17 * 0)
			r17 = (r10 * (-0.51457319739870866))
			r10 = exp2(r17)
			r17 = fma(r10, (-3.3333332008785725), 3.3333332008785725)
			r10 = (r1 < 0.0010000000474974513)
			r21 = fma(r17, r5, r18)
			r18 = fma(r17, r2, r19)
			r19 = fma(r17, r6, r20)
			r17 = (r1 * (-0.51457319739870866))
			r20 = exp2(r17)
			r17 = fma((-2.8036730775974545), r20, 2.8036730775974545)
			r20 = (0.0 - r17)
			r17 = (r1 + r20)
			r20 = (r17 * 3.3333332008785725)
			r17 = (r20 * 0)
			r20 = (r17 * 0)
			r22 = (r17 * (-1))
			r23 = (r17 * 0)
			r17 = (r1 * (-0.51457319739870866))
			r1 = exp2(r17)
			r17 = fma(r1, (-3.3333332008785725), 3.3333332008785725)
			r1 = fma(r17, r2, r22)
			r22 = fma(r17, r5, r20)
			r20 = fma(r17, r6, r23)
			r17 = r22
			r22 = r1
			r1 = r20
			if r10 then
				r10 = (r5 * r5)
				r20 = fma(r2, r2, r10)
				r10 = fma(r6, r6, r20)
				r20 = rsq(r10)
				r10 = (r20 * r5)
				r5 = (r20 * r2)
				r2 = (r20 * r6)
				r6 = fma(r10, (-0.0010000000474974513), r21)
				r10 = fma(r5, (-0.0010000000474974513), r18)
				r5 = fma(r2, (-0.0010000000474974513), r19)
				r17 = r6
				r22 = r10
				r1 = r5
			end
			r5 = (0.0 - r17)
			r17 = (r21 + r5)
			r5 = (0.0 - r22)
			r22 = (r18 + r5)
			r5 = (0.0 - r1)
			r1 = (r19 + r5)
			r5 = (r17 * r11)
			r10 = (r17 * r7)
			r6 = (r17 * r14)
			r17 = fma(r22, r12, r5)
			r5 = fma(r22, r8, r10)
			r10 = fma(r22, r15, r6)
			r22 = fma(r1, r13, r17)
			r17 = fma(r1, r9, r5)
			r5 = fma(r1, r16, r10)
			r10 = (0.0 + r22)
			r22 = (0.0 + r5)
			r5 = (0.0 + r17)
			r17 = (r10 * r10)
			r1 = (r3 + (-0.20999999344348907))
			r6 = fma(r22, r22, r17)
			r17 = (r3 + 0)
			r2 = fma((-0.58939977947474842), r1, 0.8399999737739563)
			r20 = A.ScaleAttr[4]
			r23 = fma(r5, r5, r6)
			r6 = A.EmtMat0Attr[4]
			r24 = fma(r17, (-0.76190491057848375), 1)
			r25 = sqrt(r23)
			r23 = fma(r17, 0, 1)
			r17 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r28 = fma((-0.16000007629394075), r1, 1)
			r1 = (r3 >= 0)
			r29 = (r1 and 1.0 or 0.0)
			r1 = (r3 + (-0.46000000834465027))
			r30 = (r3 >= 0.20999999344348907)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (r3 + (-0.75999999046325684))
			r32 = fma(r29, (-1), 1)
			r33 = fma(r29, (-1), 1)
			r34 = fma((-0.6098334358036579), r1, 0.69265002012252808)
			r35 = (r25 < 0.0010000000474974513)
			r25 = (0.0 - r31)
			r36 = fma(r29, r25, r29)
			r29 = fma((-0.33333323399225279), r1, 0.95999997854232788)
			r1 = (r3 + (-0.89999997615814209))
			r25 = fma((-0.7010716064730651), r30, 0.50970000028610229)
			r37 = fma((-1.1953572234450636), r30, 0.86000001430511475)
			r30 = fma(r23, r36, r32)
			r23 = fma(r24, r36, r33)
			r36 = fma((-0.51549958813200281), r1, 0.41154998540878296)
			r33 = fma((-2.1264998015165801), r1, 0.69265002012252808)
			r1 = fma(r21, r20, r17)
			r17 = (r3 >= 0.46000000834465027)
			r24 = (r17 and 1.0 or 0.0)
			r17 = fma(r18, r20, r26)
			r26 = r10
			r10 = r22
			r22 = r5
			if r35 then
				r35 = (r21 * r7)
				r5 = (r21 * r14)
				r32 = (r21 * r11)
				r21 = fma(r18, r8, r35)
				r35 = fma(r18, r15, r5)
				r5 = fma(r18, r12, r32)
				r32 = fma(r19, r9, r21)
				r21 = fma(r19, r16, r35)
				r35 = fma(r19, r13, r5)
				r5 = (0.0 + r32)
				r32 = (0.0 + r21)
				r21 = (0.0 + r35)
				r26 = r21
				r10 = r32
				r22 = r5
			end
			r5 = (r1 * r11)
			r11 = A.EmtMat1Attr[4]
			r32 = (r26 * r26)
			r21 = fma(r19, r20, r27)
			r20 = A.EmtMat2Attr[4]
			r27 = (r1 * r14)
			r14 = fma(r17, r12, r5)
			r5 = fma(r10, r10, r32)
			r32 = (r1 * r7)
			r7 = (0.0 - r24)
			r1 = fma(r31, r7, r31)
			r7 = (r3 >= 0.75999999046325684)
			r31 = (r7 and 1.0 or 0.0)
			r7 = fma(r17, r15, r27)
			r27 = fma(r21, r13, r14)
			r14 = fma(r22, r22, r5)
			r5 = fma(r17, r8, r32)
			r32 = rsq(r14)
			r14 = (r3 >= 0.89999997615814209)
			r8 = (r14 and 1.0 or 0.0)
			r14 = fma(r21, r16, r7)
			r7 = A.ScaleAttr[2]
			K[14] = (r27 + r6)
			r6 = (0.0 - r31)
			r27 = fma(r24, r6, r24)
			r24 = fma(r28, r1, r30)
			r28 = fma(r21, r9, r5)
			r5 = fma(r2, r1, r23)
			r2 = (0.0 - r8)
			r1 = fma(r31, r2, r31)
			K[11] = (r14 + r11)
			r11 = (0.0 - W[17][1])
			r14 = (K[14] + r11)
			r11 = fma(r29, r27, r24)
			K[19] = (r32 * r10)
			K[9] = (r28 + r20)
			r20 = (0.0 - W[17][2])
			r28 = (K[11] + r20)
			r20 = (r14 * r14)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = fma(r34, r27, r5)
			K[10] = (r32 * r22)
			r22 = (0.0 - W[16][3])
			r34 = (K[19] * r22)
			r22 = fma(r37, r1, r11)
			r37 = fma(r28, r28, r20)
			r28 = (0.0 - r3)
			r20 = fma(r8, r28, r8)
			r28 = (0.0 - W[17][3])
			r8 = (K[9] + r28)
			r28 = fma(r25, r1, r14)
			K[13] = (r32 * r26)
			r32 = (0.0 - W[16][1])
			r26 = (K[10] * r32)
			r32 = (0.0 - W[16][2])
			r14 = (0.0 - r34)
			r34 = fma(K[10], r32, r14)
			r32 = fma(r33, r20, r22)
			r22 = fma(r8, r8, r37)
			r37 = fma(r36, r20, r28)
			r28 = sqrt(r22)
			r22 = (0.0 - W[16][2])
			r20 = (K[13] * r22)
			r22 = (0.0 - W[16][3])
			r36 = (0.0 - r26)
			r26 = fma(K[13], r22, r36)
			r36 = (r34 * r34)
			r22 = fma(r3, 0.47999998927116394, r32)
			r32 = fma(r3, 0.36000001430511475, r37)
			r37 = (0.0 - W[16][1])
			r3 = (0.0 - r20)
			r20 = fma(K[19], r37, r3)
			r3 = fma(r26, r26, r36)
			r36 = (r22 * r7)
			r22 = (r4 * r32)
			K[7] = (r28 > 10)
			r32 = fma(r20, r20, r3)
			K[16] = (r36 * D[3][3])
			r36 = rsq(r32)
			K[18] = (r22 * D[3][2])
			r22 = mn(r28, 10)
			K[15] = (r34 * r36)
			K[17] = (r26 * r36)
			K[20] = (r20 * r36)
			if K[7] then
				K[8] = mx(r28, 100)
			end
			K[12] = (r22 * 0.10000000000000001)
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
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, (-1), r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[16] * r5)
			r5 = (K[18] * r9)
			r7 = r9
			if K[7] then
				r7 = 100
			end
			r9 = r7
			if K[7] then
				r6 = (1.0 / r7)
				r9 = r6
			end
			r6 = (K[13] * r8)
			r7 = (K[19] * r8)
			r10 = (K[10] * r8)
			r8 = fma(K[15], r5, r6)
			r11 = r6
			r6 = r8
			if K[7] then
				r11 = K[8]
			end
			r12 = fma(K[17], r5, r7)
			r7 = fma(K[20], r5, r10)
			r10 = (0.0 + r8)
			if K[7] then
				r8 = (r11 * r9)
				r6 = r8
			end
			r8 = (0.0 + r12)
			r12 = (0.0 + r7)
			r7 = fma(K[12], r10, K[14])
			r9 = r7
			if K[7] then
				r7 = fma(r10, r6, K[14])
				r9 = r7
			end
			r7 = fma(K[12], r8, K[11])
			r10 = r7
			if K[7] then
				r7 = fma(r8, r6, K[11])
				r10 = r7
			end
			r7 = fma(K[12], r12, K[9])
			r8 = r7
			if K[7] then
				r7 = fma(r12, r6, K[9])
				r8 = r7
			end
			r7 = (r9 * W[0][1])
			r12 = (r9 * W[1][1])
			r6 = (r9 * W[2][1])
			r11 = fma(r10, W[0][2], r7)
			r7 = fma(r10, W[1][2], r12)
			r12 = fma(r10, W[2][2], r6)
			r6 = (r9 * W[3][1])
			r5 = fma(r8, W[0][3], r11)
			r11 = fma(r8, W[1][3], r7)
			r7 = fma(r8, W[2][3], r12)
			r12 = fma(r10, W[3][2], r6)
			r6 = (r5 + W[0][4])
			r5 = (r11 + W[1][4])
			r11 = (r7 + W[2][4])
			r7 = fma(r8, W[3][3], r12)
			r12 = (r6 * W[7][1])
			r13 = (r11 + 0.25)
			r11 = (r7 + W[3][4])
			r7 = fma(r5, W[7][2], r12)
			r12 = (r6 * W[6][1])
			r6 = fma(r13, W[7][3], r7)
			r7 = fma(r5, W[6][2], r12)
			r12 = (r9 * W[11][1])
			r5 = (r9 * W[9][1])
			r14 = (r9 * W[8][1])
			r9 = fma(r11, W[7][4], r6)
			r6 = fma(r13, W[6][3], r7)
			r7 = (1.0 / r9)
			r9 = fma(r10, W[11][2], r12)
			r12 = fma(r10, W[8][2], r14)
			r14 = fma(r10, W[9][2], r5)
			r10 = fma(r11, W[6][4], r6)
			r11 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[8][3], r12)
			r12 = fma(r8, W[9][3], r14)
			r8 = (r10 * r7)
			r10 = (r11 + W[11][4])
			r11 = (r9 + W[8][4])
			r9 = (r12 + W[9][4])
			r12 = (r8 * r10)
			r3 = r11
			r4 = r9
			r1 = r12
			r2 = r10
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

